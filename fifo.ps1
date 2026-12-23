# FIFO: санах ойд хамгийн түрүүнд орсон хуудсыг гаргана
function Invoke-FIFO {
    param([int[]]$Pages, [int]$Size)

    $slots  = New-Object object[] $Size    # фрэймүүд ($null = хоосон)
    $next   = 0                            # дараа нь солих фрэймийн дугаар
    $faults = 0
    $steps  = @()

    foreach ($page in $Pages) {
        $isFault = [Array]::IndexOf($slots, $page) -lt 0
        if ($isFault) {
            $slots[$next] = $page
            $next = ($next + 1) % $Size
            $faults++
        }
        $steps += [pscustomobject]@{ Page = $page; Frames = $slots.Clone(); Fault = $isFault }
    }
    [pscustomobject]@{ Steps = $steps; Faults = $faults }
}
