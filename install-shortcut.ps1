param(
    [Parameter(Mandatory = $true)][string]$VictoryRoot,
    [Parameter(Mandatory = $true)][string]$Game,
    [string]$CacheDir,
    [string]$Name = 'GTA BEST YET'
)
# Creates a desktop shortcut that runs play-best-yet.ps1 from this folder.
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$script = Join-Path $here 'play-best-yet.ps1'
if (-not (Test-Path $script)) { throw "not found: $script" }
if (-not $CacheDir) { $CacheDir = Join-Path $VictoryRoot 'cache' }

$desk = [Environment]::GetFolderPath('Desktop')
$lnkPath = Join-Path $desk ($Name + '.lnk')
$sh = New-Object -ComObject WScript.Shell
$lnk = $sh.CreateShortcut($lnkPath)
$lnk.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$lnk.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $script + '" -VictoryRoot "' + $VictoryRoot + '" -Game "' + $Game + '" -CacheDir "' + $CacheDir + '" -Borderless'
$lnk.WorkingDirectory = $VictoryRoot
$lnk.Description = 'GTA VI via VIctory: -Fast, pipelines-from-pieces off, windows in card memory'
$lnk.Save()
Write-Host "shortcut: $lnkPath"
