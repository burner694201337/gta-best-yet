param(
    # The tree to build: the snapshot in this repo (default) or your own copy of it.
    [string]$Source = (Join-Path $PSScriptRoot 'source'),
    [ValidateSet('release', 'diag')][string]$Profile = 'release',
    [switch]$Diagnostics
)
# Builds the layer from the snapshot in this repo; the result is what GTA BEST YET runs.
$ErrorActionPreference = 'Continue'
$root = (Resolve-Path $Source).Path
if (-not (Test-Path (Join-Path $root 'Cargo.toml'))) { throw "no Cargo.toml under $root" }

Set-Location $root
$cargoVersion = (& cargo --version 2>&1 | Out-String).Trim()
"cargo: $cargoVersion"
"tree : $root"

$cargoArgs = @('build', '-p', 'victory', '--locked')
if ($Profile -eq 'diag') { $cargoArgs += @('--profile', 'diag') } else { $cargoArgs += '--release' }
if ($Diagnostics -or $Profile -eq 'diag') { $cargoArgs += @('--features', 'diagnostics') }

"build: cargo " + ($cargoArgs -join ' ')
$sw = [System.Diagnostics.Stopwatch]::StartNew()
& cargo @cargoArgs
$code = $LASTEXITCODE
$sw.Stop()
"build exit=$code in {0:N0} s" -f $sw.Elapsed.TotalSeconds

$exe = if ($Profile -eq 'diag') { Join-Path $root 'target\diag\victory.exe' } else { Join-Path $root 'target\release\victory.exe' }
if (Test-Path $exe) {
    $f = Get-Item $exe
    "binary: {0}  {1:N0} bytes  {2:yyyy-MM-dd HH:mm:ss}" -f $f.FullName, $f.Length, $f.LastWriteTime
    exit 0
} else {
    "no binary produced"
    exit 1
}
