# Diagnostico no destructivo: no instala ni modifica nada.
Write-Host "=== ENTORNO WINDOWS ==="
Get-Command python,py,git,dbt -ErrorAction SilentlyContinue |
    Select-Object Name,Source | Format-Table -AutoSize
if (Get-Command python -ErrorAction SilentlyContinue) { python --version }
if (Get-Command git -ErrorAction SilentlyContinue) { git --version }
if (Get-Command dbt -ErrorAction SilentlyContinue) { dbt --version }
Write-Host "=== PROYECTO ==="
Get-ChildItem -Path $PSScriptRoot -Force | Select-Object Name
