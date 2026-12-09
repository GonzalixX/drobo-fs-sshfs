# Funciones compartidas por los scripts de Windows. Se carga con: . "$PSScriptRoot\_comun.ps1"

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot '..\..')

function Get-DroboConfig {
    $ruta = Join-Path $RepoRoot 'config\drobo.config.ps1'
    if (-not (Test-Path $ruta)) {
        throw "No existe $ruta. Copia config\drobo.config.example.ps1 a config\drobo.config.ps1 y rellénalo."
    }
    . $ruta
    foreach ($k in 'Usuario', 'Host') {
        if ($DroboConfig[$k] -match '^(NOMBRE_USUARIO|IP_PUBLICA_O_DDNS)$') {
            throw "Falta rellenar '$k' en $ruta."
        }
    }
    return $DroboConfig
}

function Get-DroboUnc([hashtable]$c) {
    # \\sshfs.kr\usuario@host!puerto\ruta\absoluta  (sshfs.kr = clave id_rsa + ruta desde /)
    $ruta = $c.Ruta.Trim('/') -replace '/', '\'
    return "\\sshfs.kr\$($c.Usuario)@$($c.Host)!$($c.Puerto)\$ruta"
}

function Get-ClavePrivada { Join-Path $env:USERPROFILE '.ssh\id_rsa' }

function Test-WinFsp {
    (Test-Path 'HKLM:\SOFTWARE\WOW6432Node\WinFsp') -or (Test-Path 'HKLM:\SOFTWARE\WinFsp')
}

function Test-SshfsWin {
    (Test-Path 'C:\Program Files\SSHFS-Win\bin\sshfs-win.exe') -or
    (Test-Path 'C:\Program Files (x86)\SSHFS-Win\bin\sshfs-win.exe')
}

function Write-Ok([string]$m)    { Write-Host "  [OK]    $m" -ForegroundColor Green }
function Write-Fallo([string]$m) { Write-Host "  [FALLO] $m" -ForegroundColor Red }
function Write-Aviso([string]$m) { Write-Host "  [AVISO] $m" -ForegroundColor Yellow }
