<#
.SYNOPSIS
    Monta el share del Drobo como unidad de red persistente con un nombre amigable.
.DESCRIPTION
    1. Comprueba WinFsp, SSHFS-Win y la clave id_rsa.
    2. Comprueba que el puerto SSH responde.
    3. net use <Letra>: \\sshfs.kr\usuario@host!puerto\ruta /persistent:yes
    4. Renombra la unidad en el Explorador (p. ej. "Proyectos (Z:)").
    5. Con -TareaReconexion, registra una tarea al iniciar sesión que la vuelve a montar
       si Windows no lo hizo (portátiles que arrancan sin red).
.EXAMPLE
    .\3-montar-unidad.ps1
.EXAMPLE
    .\3-montar-unidad.ps1 -TareaReconexion
#>
param(
    [switch]$TareaReconexion,
    [switch]$Silencioso   # usado por la propia tarea de reconexión
)
. "$PSScriptRoot\_comun.ps1"

$c     = Get-DroboConfig
$unc   = Get-DroboUnc $c
$letra = "$($c.Letra.TrimEnd(':')):"

# --- Comprobaciones -----------------------------------------------------------
if (-not (Test-WinFsp))   { throw 'Falta WinFsp. Ejecuta 1-instalar-dependencias.ps1' }
if (-not (Test-SshfsWin)) { throw 'Falta SSHFS-Win. Ejecuta 1-instalar-dependencias.ps1' }
if (-not (Test-Path (Get-ClavePrivada))) { throw 'Falta ~\.ssh\id_rsa. Ejecuta 2-generar-clave.ps1' }

if (Test-Path "$letra\") {
    if (-not $Silencioso) { Write-Ok "$letra ya está montada" }
    exit 0
}

$tcp = Test-NetConnection -ComputerName $c.Host -Port $c.Puerto -WarningAction SilentlyContinue
if (-not $tcp.TcpTestSucceeded) {
    if ($Silencioso) { exit 1 }
    throw "No hay respuesta en $($c.Host):$($c.Puerto). ¿Hay red? ¿Está el router reenviando el puerto?"
}

# --- Montaje ------------------------------------------------------------------
# Si quedó un mapeo antiguo desconectado en esa letra, se elimina primero.
net use $letra /delete /y 2>$null | Out-Null

if (-not $Silencioso) { Write-Host "Montando $letra -> $unc" }
net use $letra $unc /persistent:yes
if ($LASTEXITCODE -ne 0) {
    if ($Silencioso) { exit 1 }
    throw 'Fallo al montar. Ejecuta diagnostico.ps1 (error 67 = clave, ruta o puerto; ver docs/08).'
}

# --- Nombre amigable ----------------------------------------------------------
# Equivale a "Cambiar nombre" en el Explorador; Windows lo guarda en
# HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\MountPoints2\<unc con #>\_LabelFromReg
try {
    (New-Object -ComObject Shell.Application).NameSpace("$letra\").Self.Name = $c.Nombre
} catch {
    $clave = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\MountPoints2\' + ($unc -replace '\\', '#')
    New-Item -Path $clave -Force | Out-Null
    Set-ItemProperty -Path $clave -Name '_LabelFromReg' -Value $c.Nombre
}
if (-not $Silencioso) { Write-Ok "Unidad '$($c.Nombre) ($letra)' lista. Se reconectará al iniciar sesión." }

# --- Tarea de reconexión opcional --------------------------------------------
if ($TareaReconexion) {
    $nombreTarea = 'Drobo - montar unidad'
    $accion  = New-ScheduledTaskAction -Execute 'powershell.exe' `
               -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Silencioso"
    $disparo = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
    $disparo.Delay = 'PT45S'   # margen para que el Wi-Fi conecte
    $ajustes = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
               -StartWhenAvailable -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 2)
    Register-ScheduledTask -TaskName $nombreTarea -Action $accion -Trigger $disparo -Settings $ajustes -Force | Out-Null
    Write-Ok "Tarea programada '$nombreTarea' registrada (al iniciar sesión, con 45 s de retraso)."
}
