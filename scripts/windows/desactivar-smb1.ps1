#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Desactiva SMB1 en el portátil (se activó temporalmente para acceder al Drobo por SMB).
.DESCRIPTION
    SMB1 es obsoleto e inseguro. La unidad del Drobo va por SSHFS y no lo necesita.
    Requiere reiniciar para completarse.
#>
$f = Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
if ($f.State -eq 'Disabled') {
    Write-Host 'SMB1 ya está desactivado.' -ForegroundColor Green
    return
}
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart | Out-Null
Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol | Select-Object FeatureName, State
Write-Host 'Reinicia el equipo para completar el cambio.' -ForegroundColor Yellow
