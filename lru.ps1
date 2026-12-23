# LRU: хамгийн удаан ашиглагдаагүй хуудсыг гаргана
function Invoke-LRU {
    param([int[]]$Pages, [int]$Size)

    $slots    = New-Object object[] $Size
    $lastUsed = New-Object int[] $Size     # фрэйм бүрийг сүүлд ашигласан алхам
    $faults   = 0
    $steps    = @()

    for ($i = 0; $i -lt $Pages.Count; $i++) {
        $page = $Pages[$i]
        $pos = [Array]::IndexOf($slots, $page)
        $isFault = $pos -lt 0
        if ($isFault) {
            $pos = [Array]::IndexOf($slots, $null)     # хоосон фрэйм байна уу
            if ($pos -lt 0) {
                $pos = 0
                for ($k = 1; $k -lt $Size; $k++) {
                    if ($lastUsed[$k] -lt $lastUsed[$pos]) { $pos = $k }
                }
            }
            $slots[$pos] = $page
            $faults++
        }
        $lastUsed[$pos] = $i               # hit, fault аль алинд шинэчилнэ
        $steps += [pscustomobject]@{ Page = $page; Frames = $slots.Clone(); Fault = $isFault }
    }
    [pscustomobject]@{ Steps = $steps; Faults = $faults }
}
