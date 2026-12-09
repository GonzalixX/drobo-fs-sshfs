<#
.SYNOPSIS
    Revisa, en orden, todo lo que tiene que estar bien para que la unidad del Drobo monte.
.DESCRIPTION
    No cambia nada. Cada línea dice OK / FALLO y qué hacer. Cubre las causas típicas del
    "Error de sistema 67" de SSHFS-Win.
#>
. "$PSScriptRoot\_comun.ps1"
$fallos = 0
function Fallo([string]$m) { Write-Fallo $m; $script:fallos++ }

Write-Host "`n== Software ==" -ForegroundColor Cyan
if (Test-WinFsp)   { Write-Ok 'WinFsp instalado' }    else { Fallo 'WinFsp no instalado -> 1-instalar-dependencias.ps1' }
if (Test-SshfsWin) { Write-Ok 'SSHFS-Win instalado' } else { Fallo 'SSHFS-Win no instalado -> 1-instalar-dependencias.ps1' }

$prov = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\NetworkProvider\Order' -ErrorAction SilentlyContinue).ProviderOrder
if ($prov -match 'WinFsp\.Np') { Write-Ok 'WinFsp registrado como proveedor de red' }
else { Fallo 'WinFsp.Np no está en NetworkProvider\Order -> reinstalar WinFsp y reiniciar' }

$kr = 'HKLM:\SOFTWARE\WOW6432Node\WinFsp\Services\sshfs.kr', 'HKLM:\SOFTWARE\WinFsp\Services\sshfs.kr' |
      Where-Object { Test-Path $_ } | Select-Object -First 1
if ($kr) { Write-Ok 'Prefijo \\sshfs.kr\ registrado' } else { Fallo 'No existe el servicio sshfs.kr -> reinstalar SSHFS-Win' }

Write-Host "`n== Clave ==" -ForegroundColor Cyan
$clave = Get-ClavePrivada
if (Test-Path $clave) {
    Write-Ok "Existe $clave"
    $null = ssh-keygen -y -P x -f $clave 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Ok 'Sin passphrase' }
    else { Fallo 'La clave tiene passphrase -> ssh-keygen -p -f "$env:USERPROFILE\.ssh\id_rsa"' }
} else {
    Fallo "No existe $clave (SSHFS-Win busca ese nombre exacto) -> 2-generar-clave.ps1"
    $otras = Get-ChildItem "$env:USERPROFILE\.ssh\id_*" -Exclude '*.pub' -ErrorAction SilentlyContinue
    if ($otras) { Write-Aviso "Hay otras claves: $($otras.Name -join ', '). Copia la buena como id_rsa (y su .pub)." }
}

Write-Host "`n== Red ==" -ForegroundColor Cyan
try { $c = Get-DroboConfig } catch { Fallo $_.Exception.Message; $c = $null }
if ($c) {
    $tcp = Test-NetConnection -ComputerName $c.Host -Port $c.Puerto -WarningAction SilentlyContinue
    if ($tcp.TcpTestSucceeded) { Write-Ok "$($c.Host):$($c.Puerto) responde" }
    else { Fallo "$($c.Host):$($c.Puerto) no responde -> red, router o Drobo apagado" }

    if ($tcp.TcpTestSucceeded -and (Test-Path $clave)) {
        $out = ssh -i $clave -p $c.Puerto -o BatchMode=yes -o ConnectTimeout=8 -o StrictHostKeyChecking=accept-new `
               "$($c.Usuario)@$($c.Host)" "test -d '$($c.Ruta)' && echo RUTA_OK" 2>&1
        if ($LASTEXITCODE -eq 0 -and "$out" -match 'RUTA_OK') { Write-Ok "Login por clave correcto y existe $($c.Ruta)" }
        elseif ($LASTEXITCODE -eq 0) { Fallo "Login correcto pero no existe $($c.Ruta)" }
        else { Fallo "Login por clave rechazado -> ¿está la .pub en authorized_keys de '$($c.Usuario)'? ($out)" }
    }

    Write-Host "`n== Unidad ==" -ForegroundColor Cyan
    $letra = "$($c.Letra.TrimEnd(':')):"
    Write-Host "  UNC esperada: $(Get-DroboUnc $c)"
    if (Test-Path "$letra\") { Write-Ok "$letra montada" } else { Write-Aviso "$letra no montada -> 3-montar-unidad.ps1" }
}

Write-Host ''
if ($fallos -eq 0) { Write-Host 'Todo correcto.' -ForegroundColor Green }
else { Write-Host "$fallos problema(s). Más detalle en docs/08-resolucion-de-problemas.md" -ForegroundColor Red }
