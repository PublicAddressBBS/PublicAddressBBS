#requires -Version 5.1
#requires -RunAsAdministrator
[CmdletBinding()]
param([string]$Config,[switch]$Enable)
$ErrorActionPreference='Stop'
if (!$Config) { $Config=Join-Path $PSScriptRoot 'environment.json' }
. (Join-Path $PSScriptRoot 'Environment.ps1')
$c=Read-Environment $Config
$name=$c.ServiceName
$dest=Join-Path $env:ProgramFiles $name
$taskName="$name Watchdog"
if (Get-Service -Name $name -ErrorAction SilentlyContinue) { throw "Service $name already exists; refusing to overwrite it." }
if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) { throw "Task $taskName already exists." }
if (Test-Path -LiteralPath $dest) { throw "Installation directory already exists: $dest" }
New-Item -ItemType Directory -Path $dest | Out-Null
$wrapper=Join-Path $dest ($name+'.exe')
# Pin the executable, not just its URL. This is the upstream WinSW 2.12.0 x64 asset.
$uri='https://github.com/winsw/winsw/releases/download/v2.12.0/WinSW-x64.exe'
$expected='05B82D46AD331CC16BDC00DE5C6332C1EF818DF8CEEFCD49C726553209B3A0DA'
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $wrapper
if ((Get-FileHash -LiteralPath $wrapper -Algorithm SHA256).Hash -ne $expected) { throw 'WinSW checksum mismatch. Service not installed.' }
$runtime=$c.RuntimeDirectory
New-Item -ItemType Directory -Force -Path (Join-Path $runtime 'logs') | Out-Null
# The signed-in operator may pause the watchdog and hold deployment leases.
# Executable code and the SYSTEM task's config remain under protected Program Files.
$operator=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
& icacls.exe $runtime /grant "*${operator}:(OI)(CI)M" | Out-Null
if ($LASTEXITCODE) { throw 'Could not grant maintenance access' }
Set-Content -LiteralPath (Join-Path $runtime 'maintenance') -Value 'Initial setup; remove after account setup and acceptance checks.'
foreach ($file in @('Watch-BBS.ps1','Environment.ps1','Start-VM.ps1')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination $dest
}
# Store a protected service copy of the secret, independent of the user's profile.
$serviceSecret=Join-Path $dest 'vnc-password.txt'
Copy-Item -LiteralPath $c.PasswordFile -Destination $serviceSecret
$acl=Get-Acl -LiteralPath $c.PasswordFile
Set-Acl -LiteralPath $serviceSecret -AclObject $acl
$c.PasswordFile=$serviceSecret
$c | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $dest 'environment.json') -Encoding UTF8
$escape={param($text) [Security.SecurityElement]::Escape([string]$text)}
$xml=@"
<service>
  <id>$name</id>
  <name>Public Address - $name</name>
  <description>Public Address Mac OS 9 guest. Prod autostarts; Dev and deployment receivers are manual.</description>
  <executable>$(& $escape $c.QemuPath)</executable>
  <arguments>$(& $escape (Get-QemuArguments $c -Headless))</arguments>
  <workingdirectory>$(& $escape (Split-Path -Parent $c.DiskPath))</workingdirectory>
  <startmode>Manual</startmode>
  <stoptimeout>30sec</stoptimeout>
  <logpath>$(& $escape (Join-Path $runtime 'logs'))</logpath>
  <log mode="roll" />
</service>
"@
$xml | Set-Content -LiteralPath (Join-Path $dest ($name+'.xml')) -Encoding UTF8
New-Service -Name $name -BinaryPathName ('"'+$wrapper+'"') -DisplayName "Public Address - $name" -StartupType Disabled | Out-Null
$action=New-ScheduledTaskAction -Execute "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument ('-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "'+(Join-Path $dest 'Watch-BBS.ps1')+'"')
$boot=New-ScheduledTaskTrigger -AtStartup
$repeat=New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 1)
$taskSettings=New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 3) -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger @($boot,$repeat) -Settings $taskSettings -User SYSTEM -RunLevel Highest | Out-Null
Set-Content -LiteralPath (Join-Path $runtime 'watchdog-installed') -Value '1'
if ($Enable) {
    Set-Service -Name $name -StartupType Automatic
    Start-Service -Name $name
}
Write-Output "Installed $name and $taskName. Watchdog is paused by $runtime\maintenance."
Write-Output 'Complete first-account setup and check Telnet/VNC before removing that maintenance file.'
Write-Output "For build/deploy targets, set watchdogDirectory to $runtime."
