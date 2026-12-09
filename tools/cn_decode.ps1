param([string]$InFile, [string]$OutFile)

$cp1252 = [System.Text.Encoding]::GetEncoding(1252)

function Decode-CnString {
    param([string]$Text)
    $chars = $Text.ToCharArray()
    $sb = New-Object System.Text.StringBuilder
    $i = 0
    $n = $chars.Length
    while ($i -lt $n) {
        $c0 = [int]$chars[$i]
        if ($c0 -eq 16 -and ($i + 2) -lt $n) {
            $loByte = $cp1252.GetBytes([string]$chars[$i + 1])
            $hiByte = $cp1252.GetBytes([string]$chars[$i + 2])
            if ($loByte.Length -eq 1 -and $hiByte.Length -eq 1) {
                $cp = ([int]$loByte[0]) -bor (([int]$hiByte[0]) -shl 8)
                [void]$sb.Append([char]$cp)
                $i = $i + 3
                continue
            }
        }
        [void]$sb.Append($chars[$i])
        $i = $i + 1
    }
    return $sb.ToString()
}

$raw = [System.IO.File]::ReadAllText($InFile, [System.Text.Encoding]::UTF8)
$out = New-Object 'System.Collections.Generic.List[string]'
foreach ($line in ($raw -split "`r?`n")) {
    $q1 = $line.IndexOf('"')
    $q2 = $line.LastIndexOf('"')
    if ($q1 -lt 0 -or $q2 -le $q1) { continue }
    $keyPart = $line.Substring(0, $q1).Trim()
    $value = Decode-CnString ($line.Substring($q1 + 1, $q2 - $q1 - 1))
    $out.Add($keyPart + ' = ' + $value)
}
[System.IO.File]::WriteAllLines($OutFile, $out, (New-Object System.Text.UTF8Encoding($false)))
Write-Host ("decoded {0} lines -> {1}" -f $out.Count, $OutFile)
