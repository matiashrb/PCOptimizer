param([switch]$NoDesktopShortcut)
# Compila e instala PC Optimizer con el script mas nuevo y el logo M turquesa + accesos directos
$ErrorActionPreference = 'Continue'
$dir = Join-Path $env:ProgramData 'PCOptimizer'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$log = Join-Path $dir 'playbook.log'

function W([string]$m) {
    $l = '[' + (Get-Date -Format 'HH:mm:ss') + '] ' + $m
    Write-Host $l
    try { Add-Content -Path $log -Value $l -Encoding UTF8 } catch { }
}

try {
    $here   = Split-Path -Parent $MyInvocation.MyCommand.Path
    $exe    = Join-Path $dir 'PCOptimizer.exe'
    $ico    = Join-Path $dir 'PCOptimizer.ico'
    $ps1Dst = Join-Path $dir 'PCOptimizer.ps1'

    $srcPs1 = Join-Path $here 'PCOptimizer.ps1'
    $srcIco = Join-Path $here 'PCOptimizer.ico'
    $srcLch = Join-Path $here 'launcher.cs'
    $srcExe = Join-Path $here 'PCOptimizer.exe'

    if (Test-Path -LiteralPath $srcPs1) { Copy-Item -LiteralPath $srcPs1 -Destination $ps1Dst -Force }
    if (Test-Path -LiteralPath $srcIco) { Copy-Item -LiteralPath $srcIco -Destination $ico -Force }
    $srcDefSm = Join-Path $here 'Disable-DefenderSafeMode.ps1'
    if (Test-Path -LiteralPath $srcDefSm) { Copy-Item -LiteralPath $srcDefSm -Destination (Join-Path $dir 'Disable-DefenderSafeMode.ps1') -Force }

    # Limpiar copia vieja en LocalAppData para que nunca cargue el script o icono anterior
    $oldLocal = Join-Path $env:LOCALAPPDATA 'PCOptimizer\PCOptimizer.ps1'
    if (Test-Path -LiteralPath $oldLocal) { Remove-Item -LiteralPath $oldLocal -Force -ErrorAction SilentlyContinue }

    # Compilar PCOptimizer.exe nuevo con el PCOptimizer.ps1 actualizado y el icono M turquesa
    $built = $false
    $csc = Join-Path $env:SystemRoot 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    if (-not (Test-Path -LiteralPath $csc)) { $csc = Join-Path $env:SystemRoot 'Microsoft.NET\Framework\v4.0.30319\csc.exe' }
    if ((Test-Path -LiteralPath $csc) -and (Test-Path -LiteralPath $srcLch) -and (Test-Path -LiteralPath $ps1Dst)) {
        if (Test-Path -LiteralPath $exe) { Remove-Item -LiteralPath $exe -Force -ErrorAction SilentlyContinue }
        $cArgs = @('/nologo', '/target:winexe', '/platform:anycpu', "/out:$exe", '/reference:System.Windows.Forms.dll', "/resource:$ps1Dst,PCOptimizer.ps1")
        if (Test-Path -LiteralPath $ico) { $cArgs += "/win32icon:$ico" }
        $cArgs += $srcLch
        $out = & $csc @cArgs 2>&1
        if ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $exe)) {
            $built = $true
            W 'OK: PCOptimizer.exe compilado con el logo M turquesa y el script v8.0 (v3.3.6).'
        } else {
            W ('AVISO: csc.exe devolvio codigo ' + $LASTEXITCODE + ': ' + (($out | ForEach-Object { '' + $_ }) -join ' '))
        }
    }
    if (-not $built -and (Test-Path -LiteralPath $srcExe)) {
        Copy-Item -LiteralPath $srcExe -Destination $exe -Force
        $built = $true
    }

    $ws = New-Object -ComObject WScript.Shell
    $iconLoc = if (Test-Path -LiteralPath $ico) { $ico + ',0' } else { $exe + ',0' }
    $targets = @(
        (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\PC Optimizer.lnk')
    )
    if (-not $NoDesktopShortcut) {
        $targets += (Join-Path ([Environment]::GetFolderPath('Desktop')) 'PC Optimizer.lnk')
    }
    foreach ($lnkPath in $targets) {
        try {
            $lnk = $ws.CreateShortcut($lnkPath)
            if ($built) {
                $lnk.TargetPath = $exe
                $lnk.Arguments = ''
            } else {
                $lnk.TargetPath = 'powershell.exe'
                $lnk.Arguments = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -STA -File "' + $ps1Dst + '"'
            }
            $lnk.WorkingDirectory = $dir
            $lnk.IconLocation = $iconLoc
            $lnk.Description = 'PC Optimizer - ajustes y optimizaciones'
            $lnk.Save()
            W ('OK: acceso directo creado en ' + $lnkPath)
        } catch {
            W ('AVISO: no se pudo crear acceso directo ' + $lnkPath + ': ' + $_.Exception.Message)
        }
    }

    try {
        Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class PcoShellRefresh { [DllImport("shell32.dll")] public static extern void SHChangeNotify(int e, uint f, IntPtr a, IntPtr b); }' -ErrorAction SilentlyContinue
        [PcoShellRefresh]::SHChangeNotify(0x08000000, 0x0000, [IntPtr]::Zero, [IntPtr]::Zero)
    } catch { }
} catch {
    W ('AVISO en Install-PCOptimizer.ps1: ' + $_.Exception.Message)
}
exit 0
