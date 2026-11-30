param(
    # A VIctory tree that has these patches applied and is the build you run.
    [Parameter(Mandatory = $true)][string]$VictoryRoot
)
# Checks the two things that can be checked without compiling: every PowerShell file parses,
# and every patch matches the tree exactly (git apply --check -R succeeds == the patch is the
# difference between the tree's base and the tree as built).
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = (Resolve-Path $VictoryRoot).Path
$fail = 0

"== scripts parse =="
$scripts = @(Get-ChildItem $here -Recurse -Filter *.ps1 -File)
foreach ($s in $scripts) {
    $errs = $null
    [System.Management.Automation.Language.Parser]::ParseFile($s.FullName, [ref]$null, [ref]$errs) | Out-Null
    $state = if ($errs.Count -eq 0) { 'ok' } else { "FAIL ($($errs.Count))" }
    if ($errs.Count -ne 0) { $fail++ }
    "{0,-44} {1}" -f $s.FullName.Replace($here + '\', ''), $state
}

"== patches match the tree (reverse-apply) =="
$patches = @(Get-ChildItem (Join-Path $here 'patches') -Filter *.patch -File | Sort-Object Name)
foreach ($p in $patches) {
    & git.exe -C $root apply --check -R $p.FullName 2>$null
    $ok = ($LASTEXITCODE -eq 0)
    if (-not $ok) { $fail++ }
    "{0,-46} {1}" -f $p.Name, $(if ($ok) { 'ok' } else { 'FAIL' })
}

"== launcher is the one shipped here =="
$shipped = Join-Path $here 'launcher\play-foxhound.ps1'
$live = Join-Path $root 'scripts\play-foxhound.ps1'
if ((Test-Path $shipped) -and (Test-Path $live)) {
    $same = (Get-FileHash $shipped).Hash -eq (Get-FileHash $live).Hash
    if (-not $same) { $fail++ }
    "  identical to the tree's launcher: $same"
}

if ($fail -eq 0) { "`nall checks passed"; exit 0 } else { "`n$fail check(s) failed"; exit 1 }
