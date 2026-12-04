#requires -Version 5.1
[CmdletBinding()]
param([string]$Config,[switch]$Headless,[switch]$ShowErrors)
$ErrorActionPreference='Stop'
trap {
    if ($ShowErrors) {
        Add-Type -AssemblyName System.Windows.Forms
        [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message,'Public Address')
    } else { Write-Error $_ -ErrorAction Continue }
    exit 1
}
if (!$Config) { $Config=Join-Path $PSScriptRoot 'environment.json' }
. (Join-Path $PSScriptRoot 'Environment.ps1')
$c=Read-Environment $Config
$service=Get-Service -Name $c.ServiceName -ErrorAction SilentlyContinue
if ($service -and $service.Status -ne 'Stopped') { throw 'The headless service is active. Connect through VNC, or shut down the guest and stop its service first.' }
$other=@(Get-CimInstance Win32_Process -Filter "Name='qemu-system-ppc.exe'" | Where-Object {
    $_.CommandLine -and $_.CommandLine.IndexOf($c.DiskPath.Replace(',',',,'),[StringComparison]::OrdinalIgnoreCase) -ge 0
})
if ($other.Count) { throw 'This guest is already running.' }
$logs=Join-Path (Split-Path -Parent $Config) 'logs'
New-Item -ItemType Directory -Force -Path $logs | Out-Null
$windowStyle=if ($Headless) { 'Hidden' } else { 'Normal' }
$vm=Start-Process -FilePath $c.QemuPath -ArgumentList (Get-QemuArguments $c -Headless:$Headless) -WorkingDirectory (Split-Path -Parent $c.DiskPath) -WindowStyle $windowStyle -PassThru -RedirectStandardOutput (Join-Path $logs 'qemu-stdout.log') -RedirectStandardError (Join-Path $logs 'qemu-stderr.log')
$vm.WaitForExit()
if ($vm.ExitCode) { throw (Get-Content -LiteralPath (Join-Path $logs 'qemu-stderr.log') -Raw) }
