# Lanzador rapido de PC Optimizer (sin instalar el playbook)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$url = 'https://raw.githubusercontent.com/matiashrb/pc-optimizer/main/PCOptimizer.ps1'
$dir = Join-Path $env:ProgramData 'PCOptimizer'
$dst = Join-Path $dir 'PCOptimizer.ps1'

New-Item -ItemType Directory -Path $dir -Force | Out-Null
Write-Host 'Descargando PC Optimizer...' -ForegroundColor Cyan
Invoke-WebRequest -Uri $url -OutFile $dst -UseBasicParsing

$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($esAdmin) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $dst
} else {
    Start-Process -FilePath 'powershell.exe' -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$dst`"" -Verb RunAs
}
