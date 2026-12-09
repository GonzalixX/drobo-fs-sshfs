<#
.SYNOPSIS
    Genera la clave SSH del portátil en %USERPROFILE%\.ssh\id_rsa (tipo ed25519, sin passphrase).
.DESCRIPTION
    SSHFS-Win (prefijos sshfs.k / sshfs.kr) busca exactamente el fichero id_rsa y no admite
    passphrase, por eso la clave ed25519 se guarda con ese nombre. La parte pública (.pub)
    se copia al portapapeles para enviarla al administrador del Drobo.
.PARAMETER Nombre
    Etiqueta de la clave (aparece en authorized_keys). Por defecto, el usuario de Windows y el equipo.
#>
param(
    [string]$Nombre = "$env:USERNAME@$env:COMPUTERNAME-drobo"
)
. "$PSScriptRoot\_comun.ps1"

if (-not (Get-Command ssh-keygen -ErrorAction SilentlyContinue)) {
    throw "No se encuentra ssh-keygen. Activa 'Cliente OpenSSH' en Configuración > Aplicaciones > Características opcionales."
}

$dir   = Join-Path $env:USERPROFILE '.ssh'
$clave = Get-ClavePrivada
New-Item -ItemType Directory -Force $dir | Out-Null

if (Test-Path $clave) {
    Write-Aviso "Ya existe $clave; no se sobrescribe."
} else {
    Write-Host "Generando clave ed25519 '$Nombre'."
    Write-Host 'Cuando pida la passphrase, pulsa Enter dos veces (vacía).' -ForegroundColor Yellow
    ssh-keygen -t ed25519 -C $Nombre -f $clave
    if (-not (Test-Path $clave)) { throw 'No se ha generado la clave.' }
    Write-Ok "Clave creada en $clave"
}

# Comprobar que no tiene passphrase (SSHFS-Win no podría usarla).
# Con -P (passphrase ficticia) no pregunta: una clave sin cifrar ignora -P y devuelve 0.
$null = ssh-keygen -y -P x -f $clave 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Fallo 'La clave parece tener passphrase. Quítala con:  ssh-keygen -p -f "$env:USERPROFILE\.ssh\id_rsa"'
}

$pub = (Get-Content "$clave.pub" -Raw).Trim()
Set-Clipboard -Value $pub
Write-Host "`nClave pública (copiada al portapapeles). Envíasela al administrador:`n"
Write-Host $pub -ForegroundColor Cyan
Write-Host "`nFichero: $clave.pub"
Write-Host 'La clave PRIVADA (id_rsa, sin .pub) no se envía nunca.'
