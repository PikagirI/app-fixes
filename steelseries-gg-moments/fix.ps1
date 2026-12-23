# Unofficial fix for the SteelSeries GG "Moments" clip editor crash ("Oops") while scrubbing the timeline.
#   .\fix.ps1            apply the fix
#   .\fix.ps1 -Restore   put the original code back
#   .\fix.ps1 -Status    report whether the fix is in place (changes nothing)
# -DejaEleve ("already elevated") is internal: it stops the script from relaunching itself twice.
param([switch]$Restore, [switch]$Status, [switch]$DejaEleve, [string]$AsarPath = "C:\Program Files\SteelSeries\GG\resources\app.asar")
$ErrorActionPreference = 'Stop'
$log = Join-Path $PSScriptRoot 'last-result.txt'
function Write-Result($t) { Write-Host $t; if (-not $Status) { [IO.File]::WriteAllText($log, "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $t") } }

if (-not (Test-Path -LiteralPath $AsarPath)) { Write-Result "File not found: $AsarPath. Pass its location with -AsarPath."; exit 1 }

# Both strings have the same length, so nothing else in the file moves.
$original = 'requestRefresh:(0,i.useCallback)((()=>{_(!0)}),[_])'
$fixed    = 'requestRefresh:i.useCallback(()=>L[0]&&_(!0),[L])  '
if ($original.Length -ne $fixed.Length) { throw 'Length mismatch' }

$latin = [Text.Encoding]::GetEncoding(28591)   # 1 byte = 1 character, so string index = file offset
$fs = [IO.File]::Open($AsarPath, 'Open', 'Read', 'ReadWrite,Delete')
try { $bytes = New-Object byte[] $fs.Length; $n = 0; while ($n -lt $bytes.Length) { $n += $fs.Read($bytes, $n, $bytes.Length - $n) } } finally { $fs.Close() }
$text = $latin.GetString($bytes)
function Get-Offsets($m) { $r = @(); $i = $text.IndexOf($m, [StringComparison]::Ordinal); while ($i -ge 0) { $r += $i; $i = $text.IndexOf($m, $i + 1, [StringComparison]::Ordinal) }; , $r }
$po = Get-Offsets $original; $pf = Get-Offsets $fixed

if ($Status) {
    if ($pf.Count -eq 1 -and $po.Count -eq 0) { Write-Result 'FIXED' }
    elseif ($po.Count -eq 1 -and $pf.Count -eq 0) { Write-Result 'ORIGINAL (not fixed)' }
    else { Write-Result 'UNKNOWN (SteelSeries changed this code)' }
    exit
}
if ($Restore) { $pos = $pf; $new = $original; $done = $po } else { $pos = $po; $new = $fixed; $done = $pf }
if ($pos.Count -eq 0 -and $done.Count -eq 1) { Write-Result 'Already done, nothing to change.'; exit }
if ($pos.Count -ne 1) { Write-Result "ABORTED: expected code found $($pos.Count) times instead of once. Nothing was modified."; exit 1 }

# Relaunch as administrator at most once: the relaunched copy carries -DejaEleve.
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin -and $AsarPath -like "$env:ProgramFiles*") {
    if ($DejaEleve) { Write-Result 'FAILED: administrator rights were not granted. Nothing was modified.'; exit 1 }
    $a = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$PSCommandPath`" -DejaEleve -AsarPath `"$AsarPath`""; if ($Restore) { $a += ' -Restore' }
    Start-Process powershell.exe -Verb RunAs -WindowStyle Hidden -ArgumentList $a -Wait
    Get-Content $log -Encoding UTF8; exit
}
try {
    $fs = [IO.File]::Open($AsarPath, 'Open', 'Write', 'ReadWrite,Delete')
    try { $fs.Position = $pos[0]; $b = $latin.GetBytes($new); $fs.Write($b, 0, $b.Length) } finally { $fs.Close() }
    Write-Result $(if ($Restore) { 'Original code restored.' } else { 'Fix applied.' })
} catch { Write-Result "FAILED: $($_.Exception.Message)"; exit 1 }
