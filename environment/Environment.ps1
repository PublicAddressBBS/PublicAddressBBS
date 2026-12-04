# Shared by the desktop launcher and service installer. No machine-local defaults
# are embedded in shipped files; New-Environment.ps1 writes the local configuration.
function Read-Environment([string]$Path) {
    $c=Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
    if ([IO.Path]::GetFileName($c.QemuPath) -ine 'qemu-system-ppc.exe') { throw 'QemuPath must point to qemu-system-ppc.exe.' }
    if ($c.ServiceName -notmatch '^[A-Za-z][A-Za-z0-9_-]{0,63}$') { throw 'Invalid service name' }
    foreach ($p in @($c.DiskPath,$c.QemuPath,$c.PasswordFile,$c.RuntimeDirectory)) {
        if (![IO.Path]::IsPathRooted($p) -or $p.Contains('"') -or $p.Contains("`n") -or $p.Contains("`r")) { throw 'Configuration requires absolute paths without quotes or line breaks.' }
    }
    foreach ($p in @($c.DiskPath,$c.QemuPath,$c.PasswordFile)) {
        if (!(Test-Path -LiteralPath $p -PathType Leaf)) { throw "Missing file: $p" }
    }
    foreach ($port in @($c.ProdPort,$c.DevPort,$c.QmpPort,$c.VncPort)) {
        if ($port -lt 1 -or $port -gt 65535) { throw 'Invalid port' }
    }
    if ($c.VncPort -lt 5900 -or @($c.ProdPort,$c.DevPort,$c.QmpPort,$c.VncPort | Select-Object -Unique).Count -ne 4) { throw 'Invalid or conflicting ports' }
    if ($c.TelnetAddress -notin @('127.0.0.1','0.0.0.0')) { throw 'Invalid Telnet bind address' }
    return $c
}
function Get-QemuArguments($c,[switch]$Headless) {
    # QEMU key/value options escape commas by doubling them, independently of
    # Windows quoting. Absolute disk paths also let the watchdog identify this VM.
    $disk=$c.DiskPath.Replace(',', ',,')
    $secret=$c.PasswordFile.Replace(',', ',,')
    $qemuArguments='-name "'+$c.ServiceName+'" -nodefaults -machine mac99 -device usb-tablet -accel tcg,tb-size=128 -m 512 -device VGA,edid=on -usb'
    $qemuArguments+=' -drive "if=none,id=macdisk,format=qcow2,file='+$disk+'" -device ide-hd,bus=ide.0,drive=macdisk,bootindex=0'
    $qemuArguments+=' -nic "user,model=sungem,hostfwd=tcp:'+$c.TelnetAddress+':'+$c.ProdPort+'-10.0.2.15:23,hostfwd=tcp:127.0.0.1:'+$c.DevPort+'-10.0.2.15:5555"'
    $qemuArguments+=' -rtc base=localtime -monitor none -qmp tcp:127.0.0.1:'+$c.QmpPort+',server=on,wait=off'
    $qemuArguments+=' -object "secret,id=vncpass,file='+$secret+'" -vnc 127.0.0.1:'+($c.VncPort-5900)+',password-secret=vncpass'
    $qemuArguments+=' -display '+$(if ($Headless) {'none'} else {'sdl'})
    return $qemuArguments
}
