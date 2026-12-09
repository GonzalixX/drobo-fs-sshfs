<#
.SYNOPSIS
    Instala WinFsp y SSHFS-Win (necesarios para montar el Drobo como unidad de red).
.DESCRIPTION
    Usa winget si está disponible. Si no, indica los instaladores MSI oficiales.
    Puede pedir elevación (UAC) durante la instalación.
#>
. "$PSScriptRoot\_comun.ps1"

$paquetes = @(
    @{ Id = 'WinFsp.WinFsp';       Nombre = 'WinFsp';    Ok = { Test-WinFsp };   Url = 'https://github.com/winfsp/winfsp/releases' },
    @{ Id = 'SSHFS-Win.SSHFS-Win'; Nombre = 'SSHFS-Win'; Ok = { Test-SshfsWin }; Url = 'https://github.com/winfsp/sshfs-win/releases' }
)

$winget = Get-Command winget -ErrorAction SilentlyContinue

foreach ($p in $paquetes) {
    if (& $p.Ok) { Write-Ok "$($p.Nombre) ya está instalado"; continue }

    if ($winget) {
        Write-Host "Instalando $($p.Nombre)..."
        winget install --id $p.Id --exact --silent --accept-package-agreements --accept-source-agreements
        if (& $p.Ok) { Write-Ok "$($p.Nombre) instalado" } else { Write-Fallo "$($p.Nombre) no aparece tras instalar" }
    } else {
        Write-Aviso "winget no disponible. Descarga e instala el .msi de $($p.Nombre) desde $($p.Url)"
    }
}

Write-Host "`nOrden importante: WinFsp primero, SSHFS-Win después (SSHFS-Win se registra sobre WinFsp)."
