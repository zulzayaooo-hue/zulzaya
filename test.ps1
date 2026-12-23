# Гараар болон сурах бичгийн жишээгээр шалгах тестүүд
. "$PSScriptRoot\fifo.ps1"
. "$PSScriptRoot\lru.ps1"
. "$PSScriptRoot\opt.ps1"

$cases = @(
    @{ Ref = @(1,2,3,4,1,2,5,1,2,3,4,5);                 Size = 3; FIFO = 9;  LRU = 10; OPT = 7 },
    @{ Ref = @(1,2,3,4,1,2,5,1,2,3,4,5);                 Size = 4; FIFO = 10; LRU = 8;  OPT = 6 },
    @{ Ref = @(7,0,1,2,0,3,0,4,2,3,0,3,2,1,2,0,1,7,0,1); Size = 3; FIFO = 15; LRU = 12; OPT = 9 },
    @{ Ref = @(2,3,2,1,5,2,4,5,3,2,5,2);                 Size = 3; FIFO = 9;  LRU = 7;  OPT = 6 }
)

$failed = 0
foreach ($c in $cases) {
    foreach ($name in 'FIFO', 'LRU', 'OPT') {
        $got = (& "Invoke-$name" -Pages $c.Ref -Size $c.Size).Faults
        if ($got -eq $c[$name]) { $status = 'PASS' } else { $status = 'FAIL'; $failed++ }
        Write-Host "$status  $name  фрэйм=$($c.Size)  гарсан=$got  зөв=$($c[$name])  [$($c.Ref -join ',')]"
    }
}
Write-Host "`nАмжилтгүй тест: $failed"
