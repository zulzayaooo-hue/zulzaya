# Нэмэлт боломжууд: фрэйм 1..N хүснэгт/график, Belady шалгалт
function Show-FrameTable {
    param([int[]]$Pages, [int]$MaxSize, [string[]]$Names)

    foreach ($name in $Names) {
        Write-Host "`n$name : фрэймийн тоо -> хуудасны алдаа" -ForegroundColor Cyan
        for ($n = 1; $n -le $MaxSize; $n++) {
            $count = (& "Invoke-$name" -Pages $Pages -Size $n).Faults
            Write-Host ("{0,3} | {1,4}  {2}" -f $n, $count, ('#' * [Math]::Min($count, 60)))
        }
    }
}

function Test-Belady {
    param([int[]]$Pages, [int]$MaxSize)

    Write-Host "`nBelady шалгалт (FIFO, фрэйм 1..$MaxSize)" -ForegroundColor Cyan
    $found = $false
    $prev = (Invoke-FIFO -Pages $Pages -Size 1).Faults
    for ($n = 2; $n -le $MaxSize; $n++) {
        $cur = (Invoke-FIFO -Pages $Pages -Size $n).Faults
        if ($cur -gt $prev) {
            Write-Host "Belady гажуудал: фрэйм $($n-1) -> $n, алдаа $prev -> $cur" -ForegroundColor Yellow
            $found = $true
        }
        $prev = $cur
    }
    if (-not $found) { Write-Host "Belady гажуудал илрээгүй." }
}
