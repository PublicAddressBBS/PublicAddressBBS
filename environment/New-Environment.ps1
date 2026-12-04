#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$DiskPath,
    [string]$QemuPath = "$env:ProgramFiles\qemu\qemu-system-ppc.exe",
    [ValidatePattern('^[A-Za-z][A-Za-z0-9_-]{0,63}$')][string]$ServiceName = 'PublicAddressVM',
    [string]$OutputDirectory,
    [ValidateRange(1,65535)][int]$ProdPort = 2323,
    [ValidateRange(1,65535)][int]$DevPort = 5555,
    [ValidateRange(5900,65535)][int]$VncPort = 5901,
    [ValidateRange(1,65535)][int]$QmpPort = 49179,
    [ValidateSet('127.0.0.1','0.0.0.0')][string]$TelnetAddress = '127.0.0.1',
    [switch]$DesktopShortcut
)
$ErrorActionPreference='Stop'
$DiskPath=(Resolve-Path -LiteralPath $DiskPath).Path
$QemuPath=(Resolve-Path -LiteralPath $QemuPath).Path
if ([IO.Path]::GetFileName($QemuPath) -ine 'qemu-system-ppc.exe') { throw 'QemuPath must point to qemu-system-ppc.exe (the PowerPC emulator).' }
if (@($ProdPort,$DevPort,$VncPort,$QmpPort | Select-Object -Unique).Count -ne 4) { throw 'Choose four different host ports.' }
if (!$OutputDirectory) { $OutputDirectory=Join-Path $env:LOCALAPPDATA $ServiceName }
$OutputDirectory=[IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath (Join-Path $OutputDirectory 'environment.json')) { throw 'Environment already configured. Edit its environment.json instead of regenerating credentials.' }
if (Test-Path -LiteralPath (Join-Path $OutputDirectory 'vnc-password.txt')) { throw 'A password file already exists here; refusing to overwrite it.' }
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
# VNC's classic password field has eight bytes. Generate a new local secret;
# it never belongs in the guest image, a release, or the repository.
$bytes=New-Object byte[] 8
$random=[Security.Cryptography.RandomNumberGenerator]::Create()
try { $random.GetBytes($bytes) } finally { $random.Dispose() }
$alphabet='ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'
$password=-join ($bytes | ForEach-Object { $alphabet[[int]$_ % $alphabet.Length] })
$passwordFile=Join-Path $OutputDirectory 'vnc-password.txt'
[IO.File]::WriteAllText($passwordFile,$password,[Text.Encoding]::ASCII)
$acl=New-Object Security.AccessControl.FileSecurity
$acl.SetAccessRuleProtection($true,$false)
foreach ($sid in @([Security.Principal.WindowsIdentity]::GetCurrent().User.Value,'S-1-5-18','S-1-5-32-544') | Select-Object -Unique) {
    $identity=New-Object Security.Principal.SecurityIdentifier($sid)
    $acl.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule($identity,'FullControl','Allow')))
}
Set-Acl -LiteralPath $passwordFile -AclObject $acl
$config=[ordered]@{
    ServiceName=$ServiceName; DiskPath=$DiskPath; QemuPath=$QemuPath
    ProdPort=$ProdPort; DevPort=$DevPort; VncPort=$VncPort; QmpPort=$QmpPort
    TelnetAddress=$TelnetAddress; PasswordFile=$passwordFile
    RuntimeDirectory=(Join-Path $env:ProgramData $ServiceName)
}
$configPath=Join-Path $OutputDirectory 'environment.json'
$config | ConvertTo-Json | Set-Content -LiteralPath $configPath -Encoding UTF8
foreach ($name in @('Start-VM.ps1','Environment.ps1','Watch-BBS.ps1','Install-Service.ps1')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $OutputDirectory
}
if ($DesktopShortcut) {
    $shell=New-Object -ComObject WScript.Shell
    $shortcut=$shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) ($ServiceName+'.lnk')))
    $shortcut.TargetPath="$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
    $shortcut.Arguments='-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "'+(Join-Path $OutputDirectory 'Start-VM.ps1')+'" -ShowErrors'
    $shortcut.WorkingDirectory=$OutputDirectory
    $shortcut.IconLocation="$QemuPath,0"
    $shortcut.Save()
}
Write-Output "Configured: $configPath"
Write-Output "VNC: 127.0.0.1:$VncPort; password stored privately in $passwordFile"
Write-Output 'No VM or service was started. Start-VM.ps1 opens the guest; Install-Service.ps1 installs the headless service.'
