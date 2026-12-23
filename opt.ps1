# OPT: ирээдүйд хамгийн хожуу хэрэг болох хуудсыг гаргана
function Invoke-OPT {
    param([int[]]$Pages, [int]$Size)

    $slots    = New-Object object[] $Size
    $loadedAt = New-Object int[] $Size     # тэнцвэл: эрт орсныг нь гаргана
    $faults   = 0
    $steps    = @()

    for ($i = 0; $i -lt $Pages.Count; $i++) {
        $page = $Pages[$i]
        $isFault = [Array]::IndexOf($slots, $page) -lt 0
        if ($isFault) {
            $pos = [Array]::IndexOf($slots, $null)
            if ($pos -lt 0) {
                $pos = 0
                $farthest = -1
                for ($k = 0; $k -lt $Size; $k++) {
                    # энэ хуудас дараа хэзээ хэрэг болох вэ
                    $use = $Pages.Count    # дахиж хэрэг болохгүй
                    for ($j = $i + 1; $j -lt $Pages.Count; $j++) {
                        if ($Pages[$j] -eq $slots[$k]) { $use = $j; break }
                    }
                    if ($use -gt $farthest -or ($use -eq $farthest -and $loadedAt[$k] -lt $loadedAt[$pos])) {
                        $farthest = $use
                        $pos = $k
                    }
                }
            }
            $slots[$pos] = $page
            $loadedAt[$pos] = $i
            $faults++
        }
        $steps += [pscustomobject]@{ Page = $page; Frames = $slots.Clone(); Fault = $isFault }
    }
    [pscustomobject]@{ Steps = $steps; Faults = $faults }
}
