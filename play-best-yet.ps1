param(
    # Where the VIctory tree is (the folder that holds apps/victory and scripts/play-foxhound.ps1).
    [Parameter(Mandatory = $true)][string]$VictoryRoot,
    # The title executable.
    [Parameter(Mandatory = $true)][string]$Game,
    # A cache directory that persists between runs (shaders + the pipeline book live here).
    [string]$CacheDir,
    # Start the borderless helper first, if the tree has one.
    [switch]$Borderless,
    [ValidateSet('release', 'diag')][string]$Build = 'release'
)
$ErrorActionPreference = 'Continue'

$root = (Resolve-Path $VictoryRoot).Path
$gamePath = (Resolve-Path $Game).Path
if (-not $CacheDir) { $CacheDir = Join-Path $root 'cache' }
New-Item -ItemType Directory -Force -Path $CacheDir | Out-Null

# The cache must be explicit: the launcher only keeps VICTORY_* path settings, everything else
# it purges, so VICTORY_CACHE_DIR is how a dedicated cache survives into the layer.
$env:VICTORY_CACHE_DIR = (Resolve-Path $CacheDir).Path

# Knobs this wrapper drives (read by launcher/play-foxhound.ps1):
#   PR19_NO_PIECES  pipelines-from-pieces off: ~945 pixel stages in this title do not translate,
#                   and a pipeline that cannot be made cannot be bound.
#   PR19_VRAM_WIN   the memory win: the title's memory windows in CPU-mapped card memory
#                   (VICTORY_WINDOWS_BAR_MB=4096) and the card-side copies to match
#                   (VICTORY_CARD_BUFFERS_MB=1536). Measured: RAM 18.9 -> 16.1 GB,
#                   shared 5.6 -> 2.5 GB.
$env:PR19_NO_PIECES = '1'
$env:PR19_VRAM_WIN  = '1'

if ($Borderless) {
    $helper = Join-Path $root 'scripts\win-borderless.ps1'
    if (Test-Path $helper) {
        Start-Process -FilePath 'powershell.exe' -WindowStyle Hidden -ArgumentList @(
            '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $helper, '-TimeoutSeconds', '240') | Out-Null
    } else {
        Write-Warning "no borderless helper at $helper (continuing windowed)"
    }
}

$launcher = Join-Path $root 'scripts\play-foxhound.ps1'
if (-not (Test-Path $launcher)) { throw "launcher not found: $launcher" }

& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $launcher `
    -Exe $gamePath -SeriesS -Build $Build -Fast
