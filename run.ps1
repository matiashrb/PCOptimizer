# Lanzador rapido de PC Optimizer (sin instalar el playbook)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$url = 'https://raw.githubusercontent.com/matiashrb/PCOptimizer/main/PCOptimizer.ps1'
$dir = Join-Path $env:ProgramData 'PCOptimizer'
$dst = Join-Path $dir 'PCOptimizer.ps1'

New-Item -ItemType Directory -Path $dir -Force | Out-Null
Write-Host 'Descargando PC Optimizer...' -ForegroundColor Cyan
Invoke-WebRequest -Uri $url -OutFile $dst -UseBasicParsing

$ico = Join-Path $dir 'PCOptimizer.ico'
Invoke-WebRequest -Uri ($url -replace '\.ps1$', '.ico') -OutFile $ico -UseBasicParsing

$lnkPath = Join-Path ([Environment]::GetFolderPath('Desktop')) 'PC Optimizer.lnk'
$lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($lnkPath)
$lnk.TargetPath = 'powershell.exe'
$lnk.Arguments = "-NoProfile -ExecutionPolicy Bypass -STA -File `"$dst`""
$lnk.WorkingDirectory = $dir
$lnk.IconLocation = "$ico,0"
$lnk.Save()

# Que el acceso directo se ejecute como administrador
$bytes = [IO.File]::ReadAllBytes($lnkPath)
$bytes[0x15] = $bytes[0x15] -bor 0x20
[IO.File]::WriteAllBytes($lnkPath, $bytes)

$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($esAdmin) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $dst
} else {
    Start-Process -FilePath 'powershell.exe' -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$dst`"" -Verb RunAs
}
