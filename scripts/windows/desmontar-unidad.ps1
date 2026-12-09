<#
.SYNOPSIS
    Desmonta la unidad del Drobo y, opcionalmente, elimina la tarea de reconexión.
#>
param([switch]$QuitarTarea)
. "$PSScriptRoot\_comun.ps1"

$c     = Get-DroboConfig
$letra = "$($c.Letra.TrimEnd(':')):"

net use $letra /delete /y
if ($LASTEXITCODE -eq 0) { Write-Ok "$letra desmontada" } else { Write-Aviso "$letra no estaba montada" }

if ($QuitarTarea) {
    Unregister-ScheduledTask -TaskName 'Drobo - montar unidad' -Confirm:$false -ErrorAction SilentlyContinue
    Write-Ok 'Tarea de reconexión eliminada'
}
