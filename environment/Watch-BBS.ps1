[CmdletBinding()]
param([string]$Config, [switch]$SelfTest)
$ErrorActionPreference='Stop'

function Get-RecoveryAction([bool]$Maintenance,[bool]$VmAlive,[bool]$Healthy,[int]$Failures,[double]$AgeSeconds) {
    if ($Maintenance) { return 'Maintenance' }
    if (!$VmAlive) { return 'Restart' }
    if ($Healthy) { return 'Healthy' }
    if ($AgeSeconds -lt 180) { return 'BootGrace' }
    if ($Failures -ge 3) { return 'Restart' }
    return 'Retry'
}

function Test-BbsBanner([int]$Port=2323) {
    # QEMU's forwarding socket can accept even when the guest BBS is stopped.
    # Require its real login prompt; never log in or consume a user's call quota.
    $client=[Net.Sockets.TcpClient]::new()
    try {
        $connect=$client.ConnectAsync('127.0.0.1',$Port)
        if (!$connect.Wait(2000)) { return $false }
        [void]$connect.GetAwaiter().GetResult()
        $stream=$client.GetStream(); $stream.ReadTimeout=800; $stream.WriteTimeout=800
        $deadline=[DateTime]::UtcNow.AddSeconds(12)
        $pending=[Collections.Generic.List[byte]]::new();$text=[Text.StringBuilder]::new()
        $buffer=New-Object byte[] 4096; $answered=$false
        while ([DateTime]::UtcNow -lt $deadline) {
            try { $count=$stream.Read($buffer,0,$buffer.Length) }
            catch [IO.IOException] { continue }
            if ($count -eq 0) { return $false }
            for ($j=0;$j -lt $count;$j++) { $pending.Add($buffer[$j]) }
            while ($pending.Count) {
                if ($pending[0] -ne 255) { [void]$text.Append([char]$pending[0]); $pending.RemoveAt(0); continue }
                if ($pending.Count -lt 2) { break }
                $verb=$pending[1]
                if ($verb -eq 255) { $pending.RemoveRange(0,2); continue }
                if ($verb -eq 250) {
                    $end=-1
                    for ($j=2;$j -lt $pending.Count-1;$j++) { if ($pending[$j] -eq 255 -and $pending[$j+1] -eq 240) { $end=$j; break } }
                    if ($end -lt 0) { break }
                    if ($end -ge 4 -and $pending[2] -eq 24 -and $pending[3] -eq 1) {
                        [byte[]]$reply=255,250,24,0,65,78,83,73,255,240; $stream.Write($reply,0,$reply.Length)
                    }
                    $pending.RemoveRange(0,$end+2); continue
                }
                if ($verb -lt 251) { $pending.RemoveRange(0,2); continue }
                if ($pending.Count -lt 3) { break }
                $option=$pending[2]
                if ($verb -eq 251) {
                    [byte[]]$reply=255,$(if ($option -in 1,3) {253}else{254}),$option
                    $stream.Write($reply,0,3)
                } elseif ($verb -eq 253) {
                    [byte[]]$reply=255,$(if ($option -in 3,24) {251}else{252}),$option
                    $stream.Write($reply,0,3)
                }
                $pending.RemoveRange(0,3)
            }
            $output=$text.ToString()
            if (!$answered -and $output.Contains(([char]27)+'[6n')) {
                $reply=[Text.Encoding]::ASCII.GetBytes(([char]27)+'[24;80R');$stream.Write($reply,0,$reply.Length);$answered=$true
            }
            if ($output -match '(?i)USERNAME') { return $true }
        }
        return $false
    } catch { return $false }
    finally { $client.Dispose() }
}

function Request-GuestPowerdown {
    # Best-effort power-button request. No deployment receiver or UI automation.
    $client=[Net.Sockets.TcpClient]::new()
    try {
        if (!$client.ConnectAsync('127.0.0.1',$settings.QmpPort).Wait(1500)) { return }
        $stream=$client.GetStream();$stream.ReadTimeout=1500;$stream.WriteTimeout=1500
        $reader=[IO.StreamReader]::new($stream);$writer=[IO.StreamWriter]::new($stream);$writer.AutoFlush=$true
        [void]$reader.ReadLine()
        foreach ($command in @('qmp_capabilities','system_powerdown')) {
            $writer.WriteLine('{"execute":"'+$command+'"}')
            do { $line=$reader.ReadLine(); if (!$line) { return }; $response=$line | ConvertFrom-Json } while ($null -ne $response.event)
        }
    } catch { } finally { $client.Dispose() }
}

if ($SelfTest) {
    $cases=@(
        @($true,$false,$false,3,500,'Maintenance'),
        @($false,$false,$false,0,0,'Restart'),
        @($false,$true,$true,2,500,'Healthy'),
        @($false,$true,$false,3,60,'BootGrace'),
        @($false,$true,$false,1,500,'Retry'),
        @($false,$true,$false,2,500,'Retry'),
        @($false,$true,$false,3,500,'Restart')
    )
    foreach ($case in $cases) {
        $actual=Get-RecoveryAction $case[0] $case[1] $case[2] $case[3] $case[4]
        if ($actual -ne $case[5]) { throw "Unexpected recovery action: $actual" }
    }
    'PASS: maintenance, dead VM, healthy recovery, boot grace, and three-check threshold'
    return
}

if (!$Config) { $Config=Join-Path $PSScriptRoot 'environment.json' }
$settings=Get-Content -LiteralPath $Config -Raw | ConvertFrom-Json
$serviceName=$settings.ServiceName
if ($serviceName -notmatch '^[A-Za-z][A-Za-z0-9_-]{0,63}$') { throw 'Invalid service name' }
$root=$settings.RuntimeDirectory
$statePath=Join-Path $root 'watchdog-state.json';$logPath=Join-Path $root 'watchdog.log'
$maintenance=Join-Path $root 'maintenance'
New-Item -ItemType Directory -Path $root -Force | Out-Null
$mutex=[Threading.Mutex]::new($false,('Global\'+$serviceName+'-Watchdog'))
$locked=$false
function Log([string]$message) { Add-Content -LiteralPath $logPath -Value ((Get-Date).ToUniversalTime().ToString('o')+' '+$message) }
try {
    try { $locked=$mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $locked=$true }
    if (!$locked) { return }
    $state=@{ failures=0; vmPid=0; lastRestart=''; status='Starting' }
    if (Test-Path $statePath) {
        try { $prior=Get-Content $statePath -Raw | ConvertFrom-Json; foreach ($key in @('failures','vmPid','lastRestart','status')) { if ($null -ne $prior.$key) { $state[$key]=$prior.$key } } } catch { Log 'Unreadable state; restarting health observations' }
    }
    $service=Get-CimInstance Win32_Service -Filter "Name='$serviceName'"
    if (!$service) { throw "$serviceName service not installed" }
    $vm=@(Get-CimInstance Win32_Process -Filter "Name='qemu-system-ppc.exe'" | Where-Object ParentProcessId -eq $service.ProcessId)
    $alive=($service.State -eq 'Running' -and $vm.Count -eq 1)
    $age=0
    if ($alive) {
        $age=((Get-Date)-$vm[0].CreationDate).TotalSeconds
        if ($state.vmPid -ne $vm[0].ProcessId) { $state.failures=0; $state.vmPid=$vm[0].ProcessId }
    }
    $paused=Test-Path $maintenance
    # Build/deploy holds this file exclusively; opening it proves no deploy is active.
    $deployLease=$null
    if (!$paused) {
        try { $deployLease=[IO.File]::Open((Join-Path $root 'deployment.lock'),'OpenOrCreate','ReadWrite','None') }
        catch [IO.IOException] { $paused=$true }
    }
    try {
        $healthy=if ($alive -and !$paused) { Test-BbsBanner $settings.ProdPort } else { $false }
        if ($healthy -or $paused) { $state.failures=0 } elseif ($alive -and $age -ge 180) { $state.failures=[int]$state.failures+1 }
        $action=Get-RecoveryAction $paused $alive $healthy $state.failures $age
        if ($action -eq 'Restart') {
            # A separate guest must not suppress this instance's recovery.
            # Detect our disk explicitly; QEMU also enforces its own disk lock.
            $other=@(Get-CimInstance Win32_Process -Filter "Name='qemu-system-ppc.exe'" | Where-Object {
                $_.ParentProcessId -ne $service.ProcessId -and $_.CommandLine -and
                $_.CommandLine.IndexOf($settings.DiskPath.Replace(',',',,'),[StringComparison]::OrdinalIgnoreCase) -ge 0
            })
            $recent=$state.lastRestart -and (([DateTime]::UtcNow-[DateTime]::Parse($state.lastRestart)).TotalSeconds -lt 180)
            if ($other.Count) { $action='InteractiveVmPresent' }
            elseif ($recent) { $action='RecoveryCooldown' }
            else {
                Log "Restarting service: vmAlive=$alive, failedBbsChecks=$($state.failures)"
                $state.lastRestart=[DateTime]::UtcNow.ToString('o')
                # Persist cooldown before touching the service, including when
                # Stop/Start fails. A broken start must not cause a restart loop.
                $state.status='Recovering'
                $state | ConvertTo-Json | Set-Content -LiteralPath ($statePath+'.tmp') -Encoding UTF8
                Move-Item -LiteralPath ($statePath+'.tmp') -Destination $statePath -Force
                if ($alive) {
                    Request-GuestPowerdown
                    for ($i=0;$i -lt 10;$i++) {
                        if (!(Get-Process -Id $vm[0].ProcessId -ErrorAction SilentlyContinue)) { break }
                        Start-Sleep -Seconds 1
                    }
                }
                if ((Get-Service $serviceName).Status -ne 'Stopped') { Stop-Service $serviceName -Force }
                (Get-Service $serviceName).WaitForStatus('Stopped',[TimeSpan]::FromSeconds(45))
                Start-Service $serviceName
                (Get-Service $serviceName).WaitForStatus('Running',[TimeSpan]::FromSeconds(30))
                $state.failures=0; $state.vmPid=0; $action='Restarted'
            }
        }
        if ($action -ne $state.status -or $action -eq 'Retry') { Log "$action (failed checks=$($state.failures))" }
        $state.status=$action;$state.checkedUtc=[DateTime]::UtcNow.ToString('o')
        $temporary=$statePath+'.tmp'
        $state | ConvertTo-Json | Set-Content -LiteralPath $temporary -Encoding UTF8
        Move-Item -LiteralPath $temporary -Destination $statePath -Force
    } finally { if ($deployLease) { $deployLease.Dispose() } }
} catch { Log ('ERROR '+$_.Exception.Message); exit 1 }
finally { if ($locked) { $mutex.ReleaseMutex() }; $mutex.Dispose() }
