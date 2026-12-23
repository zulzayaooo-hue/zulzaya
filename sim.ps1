# Хуудас солилтын симулятор: оролт -> тооцоо -> гаралт
[CmdletBinding()]
param(
    [string[]]$Ref,
    [string]$Frames,
    [string]$Algo = 'ALL',
    [switch]$Table,
    [switch]$Belady,
    [string]$MaxFrames = '7',
    [switch]$Random,
    [string]$Length = '12',
    [string]$MaxPage = '7'
)

. "$PSScriptRoot\fifo.ps1"
. "$PSScriptRoot\lru.ps1"
. "$PSScriptRoot\opt.ps1"
. "$PSScriptRoot\extras.ps1"

# ---------- ОРОЛТ ----------
function Stop-WithMessage([string]$Message) {
    Write-Host "Алдаа: $Message" -ForegroundColor Red
    exit 1
}

function Read-Number([string]$Text, [string]$Label, [int]$Low, [int]$High) {
    $value = 0
    if (-not [int]::TryParse($Text.Trim(), [ref]$value) -or $value -lt $Low -or $value -gt $High) {
        Stop-WithMessage "$Label нь $Low-$High хооронд бүхэл тоо байна. Оруулсан: '$Text'"
    }
    $value
}

if ($Random) {
    $len = Read-Number $Length 'Length' 1 500
    $top = Read-Number $MaxPage 'MaxPage' 0 999
    $pages = @(1..$len | ForEach-Object { Get-Random -Minimum 0 -Maximum ($top + 1) })
}
else {
    if (-not $PSBoundParameters.ContainsKey('Ref')) {
        $Ref = Read-Host 'Лавлах мөр (жишээ: 1,2,3,4,1,2)'
    }
    $parts = @(($Ref -join ' ') -split '[,;\s]+' | Where-Object { $_ -ne '' })
    if ($parts.Count -eq 0) { Stop-WithMessage 'Лавлах мөр хоосон байна.' }
    if ($parts.Count -gt 500) { Stop-WithMessage 'Лавлах мөр 500-аас урт байна.' }
    $pages = @(foreach ($p in $parts) { Read-Number $p 'Хуудасны дугаар' 0 999 })
}

if (-not $PSBoundParameters.ContainsKey('Frames')) {
    $Frames = Read-Host 'Фрэймийн тоо'
}
$size = Read-Number $Frames 'Фрэймийн тоо' 1 20
$maxSize = Read-Number $MaxFrames 'MaxFrames' 1 20

$Algo = $Algo.ToUpper()
if ($Algo -eq 'ALL') { $names = @('FIFO', 'LRU', 'OPT') }
elseif (@('FIFO', 'LRU', 'OPT') -contains $Algo) { $names = @($Algo) }
else { Stop-WithMessage "Algo нь FIFO, LRU, OPT, ALL-ын нэг байна. Оруулсан: '$Algo'" }

# ---------- ТООЦОО ба ГАРАЛТ ----------
function Show-Steps($Result, [int]$Size) {
    $head = "{0,6} {1,6} " -f 'Алхам', 'Хуудас'
    for ($k = 1; $k -le $Size; $k++) { $head += "{0,5}" -f "F$k" }
    Write-Host "$head   Алдаа"

    $i = 1
    foreach ($s in $Result.Steps) {
        $line = "{0,6} {1,6} " -f $i, $s.Page
        foreach ($f in $s.Frames) {
            if ($null -eq $f) { $line += "{0,5}" -f '-' } else { $line += "{0,5}" -f $f }
        }
        if ($s.Fault) { $line += '   *' }
        Write-Host $line
        $i++
    }
}

Write-Host "Лавлах мөр: $($pages -join ',')"
Write-Host "Фрэймийн тоо: $size"

$summary = @()
foreach ($name in $names) {
    $result = & "Invoke-$name" -Pages $pages -Size $size
    Write-Host "`n=== $name ===" -ForegroundColor Green
    Show-Steps $result $size
    Write-Host "Хуудасны алдаа: $($result.Faults)"
    $summary += "$name = $($result.Faults)"
}
Write-Host "`nНийт дүн: $($summary -join ' | ')"

if ($Table)  { Show-FrameTable -Pages $pages -MaxSize $maxSize -Names $names }
if ($Belady) { Test-Belady -Pages $pages -MaxSize $maxSize }
