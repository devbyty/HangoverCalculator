<#
Hangover Calculator – PowerShell Edition
Features:
- Add multiple drinks (ABV, size, count)
- Tolerance system (Low/Normal/High/VeryHigh)
- BAC now + BAC at bedtime
- Hangover forecast (Light / Medium / Heavy)
- Hydration plan (oz now + oz before bed)
- “One more?” based on REAL predicted BAC
- Meet God Mode Easter Egg (only triggers on insane nights)
#>

function Std-Drinks($abv, $size) {
    return ($abv / 100 * $size) / 0.6
}
function BAC($std, $w, $r, $hours) {
    $val = ($std * 5.14 / ($w * $r)) - (0.015 * $hours)
    if ($val -lt 0) { $val = 0 }
    return [math]::Round($val, 3)
}

Write-Host "=== Hangover Calculator (PowerShell Edition) ===" -ForegroundColor Cyan

$weight = Read-Host "Your weight in lbs (ex: 175)"
$start = Get-Date (Read-Host "Start time (ex: 8:00 PM)")
$now = Get-Date
$bed = Get-Date (Read-Host "Bed time (ex: 3:00 AM)")

Write-Host "`nTolerance level:"
Write-Host "1) Low – I get hungover easily"
Write-Host "2) Normal"
Write-Host "3) High – 4–6 drinks and I'm fine"
Write-Host "4) Very High – I rarely get hungover"
$tchoice = Read-Host "Choose 1–4"

switch ($tchoice) {
    1 { $tolAdj = 2; $tolLabel = "Low" }
    2 { $tolAdj = 0; $tolLabel = "Normal" }
    3 { $tolAdj = -2; $tolLabel = "High" }
    4 { $tolAdj = -3; $tolLabel = "Very High" }
    default { $tolAdj = 0; $tolLabel = "Normal" }
}

$drinks = @()
do {
    Write-Host "`nAdd a drink:"
    $abv = Read-Host "ABV % (ex: 6.5)"
    $size = Read-Host "Size oz (ex: 12)"
    $count = Read-Host "How many?"
    $drinks += [PSCustomObject]@{
        ABV = $abv
        Size = $size
        Count = $count
    }
    $more = Read-Host "Add another drink? (y/n)"
} while ($more -eq "y")

$totalStd = 0
$totalCount = 0
foreach ($d in $drinks) {
    $oneStd = Std-Drinks $d.ABV $d.Size
    $totalStd += ($oneStd * $d.Count)
    $totalCount += $d.Count
}

$hoursNow = ($now - $start).TotalHours
$hoursBed = ($bed - $start).TotalHours

$bacNow = BAC $totalStd $weight 0.73 $hoursNow
$bacBed = BAC $totalStd $weight 0.73 $hoursBed

$score = 0
if ($bacBed -gt 0.18) { $score += 4 }
elseif ($bacBed -gt 0.15) { $score += 3 }
elseif ($bacBed -gt 0.12) { $score += 2 }
elseif ($bacBed -gt 0.08) { $score += 1 }

$score += $tolAdj

if ($score -le 1) {
    $tier = "LIGHT 🍃"
    $msg = "You’ll wake up mostly fine."
}
elseif ($score -le 4) {
    $tier = "MEDIUM 🌤️"
    $msg = "Some fog, but manageable."
}
else {
    $tier = "HEAVY ☠️"
    $msg = "Expect a real hangover."
}

if ($bacBed -lt 0.06) { $baseWater = 16 }
elseif ($bacBed -lt 0.12) { $baseWater = 24 }
elseif ($bacBed -lt 0.17) { $baseWater = 32 }
else { $baseWater = 40 }

switch ($tolLabel) {
    "Low"      { $baseWater += 8 }
    "High"     { $baseWater -= 4 }
    "Very High"{ $baseWater -= 8 }
}

if ($baseWater -lt 12) { $baseWater = 12 }

$waterNow = [math]::Round($baseWater * 0.7)
$waterBed = [math]::Round($baseWater * 0.3)
$elec = ($bacBed -ge 0.12) ? "Add electrolytes if possible." : "Water is enough."

$meet = $false
$high = ($totalCount -ge 9 -or $totalStd -ge 12 -or $bacBed -ge 0.20)
$vuln = ($tolLabel -eq "Low" -or $tolLabel -eq "Normal")
if ($high -and $vuln) { $meet = $true }

Write-Host "`n=== RESULTS ===" -ForegroundColor Cyan
Write-Host ("BAC now: {0}" -f $bacNow)
Write-Host ("BAC at bed: {0}" -f $bacBed)
Write-Host ("Total standard drinks: {0}" -f $totalStd)
Write-Host ("Forecast: {0}" -f $tier)
Write-Host $msg

Write-Host "`nHydration Plan:" -ForegroundColor Cyan
Write-Host " - $waterNow oz now"
Write-Host " - $waterBed oz before bed"
Write-Host " - $elec"

if ($meet) {
    Write-Host "`n⚠️ EASTER EGG UNLOCKED — MEET GOD MODE ⚠️" -ForegroundColor Magenta
    Write-Host "Bro… what have you done."
    Write-Host "Tomorrow’s symptoms:"
    Write-Host " - Head: 10/10 thunderstorm"
    Write-Host " - Mouth: 0% humidity, 100% regret"
    Write-Host " - Anxiety: Season Finale"
    Write-Host " - Brain: Running in Safe Mode"
    Write-Host "Resurrection Time: ~5 PM"
}
