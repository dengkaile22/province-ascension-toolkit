# ============================================================================
#  cn_encode.ps1 - 把简体中文转成 EU4 汉化包（Chinese Language Mod for 1.37）
#                  使用的字节编码，用于生成本 mod 的中文本地化文件。
#
#  编码规则（从汉化包本地化文件逆出，已用 英/语/战/国/年/月/日/： 校验）：
#    1. 取汉字的 Unicode 码点 U+XXXX
#    2. 输出三字节： 0x10 , 低字节 , 高字节        （小端）
#    3. 每个字节按 Windows-1252 映射成字符
#       （0x80-0x9F 段会被映到 U+201A / U+2039 这类字符，这正是汉化包的样子）
#    4. 整个字符串按 UTF-8 + BOM 写盘
#
#  用法：
#    powershell -File cn_encode.ps1 -SelfTest
#    powershell -File cn_encode.ps1 -InPlain in.yml -OutEncoded out.yml
# ============================================================================

param(
    [string]$InPlain,
    [string]$OutEncoded,
    [switch]$SelfTest
)

$cp1252 = [System.Text.Encoding]::GetEncoding(1252)

function Encode-CnString {
    param([string]$Text)
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $Text.ToCharArray()) {
        $cp = [int]$ch
        if ($cp -lt 0x80) {
            [void]$sb.Append($ch)
        }
        else {
            $lo = $cp -band 0xFF
            $hi = ($cp -shr 8) -band 0xFF
            [void]$sb.Append([char]0x10)
            [void]$sb.Append($cp1252.GetString([byte[]]@($lo)))
            [void]$sb.Append($cp1252.GetString([byte[]]@($hi)))
        }
    }
    return $sb.ToString()
}

function Invoke-SelfTest {
    $cases = @(
        @{ ch = [char]0x82F1; expect = '10 C3 B1 E2 80 9A'; name = 'Ying' },
        @{ ch = [char]0x8BED; expect = '10 C3 AD E2 80 B9'; name = 'Yu' },
        @{ ch = [char]0x6218; expect = '10 18 62';          name = 'Zhan' },
        @{ ch = [char]0x56FD; expect = '10 C3 BD 56';       name = 'Guo' },
        @{ ch = [char]0x5E74; expect = '10 74 5E';          name = 'Nian' },
        @{ ch = [char]0x6708; expect = '10 08 67';          name = 'Yue' },
        @{ ch = [char]0x65E5; expect = '10 C3 A5 65';       name = 'Ri' },
        @{ ch = [char]0xFF1A; expect = '10 1A C3 BF';       name = 'Colon' }
    )
    $fail = 0
    foreach ($case in $cases) {
        $enc = Encode-CnString ([string]$case.ch)
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($enc)
        $hex = ($bytes | ForEach-Object { $_.ToString('X2') }) -join ' '
        $ok = ($hex -eq $case.expect)
        if (-not $ok) { $fail++ }
        $tag = 'FAIL'
        if ($ok) { $tag = 'PASS' }
        Write-Host ("{0}  {1,-6} got=[{2}]  want=[{3}]" -f $tag, $case.name, $hex, $case.expect)
    }
    Write-Host ""
    if ($fail -eq 0) { Write-Host ("self-test passed ({0}/{0})" -f $cases.Count) }
    else { Write-Host ("self-test failed on {0} case(s)" -f $fail) }
    return $fail
}

if ($SelfTest) {
    $r = Invoke-SelfTest
    exit $r
}

if (-not $InPlain -or -not $OutEncoded) {
    Write-Host "need -InPlain and -OutEncoded, or use -SelfTest"
    exit 1
}

$plain = [System.IO.File]::ReadAllText($InPlain, [System.Text.Encoding]::UTF8)
$outLines = New-Object 'System.Collections.Generic.List[string]'

foreach ($line in ($plain -split "`r?`n")) {
    $trim = $line.Trim()
    if ($trim -eq '' -or $trim.StartsWith('#')) { $outLines.Add($line); continue }

    $q1 = $line.IndexOf('"')
    $q2 = $line.LastIndexOf('"')
    if ($q1 -lt 0 -or $q2 -le $q1) { $outLines.Add($line); continue }

    $head = $line.Substring(0, $q1 + 1)
    $body = $line.Substring($q1 + 1, $q2 - $q1 - 1)
    $tail = $line.Substring($q2)

    # \n 是 EU4 的换行转义，必须原样保留，不参与编码
    $parts = $body -split '\\n'
    $encoded = ($parts | ForEach-Object { Encode-CnString $_ }) -join '\n'

    $outLines.Add($head + $encoded + $tail)
}

# ---------------------------------------------------------------------------
#  写盘前护栏：编码后的汉字三字节里只要出现
#      0x00 / 0x0A / 0x0D / 0x22 / 0x5B / 0x5C / 0x5D
#  整个 yml 或整条文本就会失效：
#      0x00  NUL 截断字符串
#      0x0A / 0x0D  LF/CR 把一行劈成两行
#      0x22  引号提前结束 value
#      0x5C  被当成转义符
#      0x5B '[' / 0x5D ']'  被文本系统当成 [命令] 分隔符，报
#            "Malformatted string ... missmatch of []" 并整条不渲染
#  汉化包 146 个文件 15 MB 语料里这七个字节一个都没有。宁可中止，也不要写出一份静默坏掉的本地化。
# ---------------------------------------------------------------------------
$fatalBytes = 0x00, 0x0A, 0x0D, 0x22, 0x5B, 0x5C, 0x5D
$fatal = New-Object 'System.Collections.Generic.List[string]'
$warn = New-Object 'System.Collections.Generic.List[string]'
foreach ($ch in $plain.ToCharArray()) {
    $cp = [int]$ch
    if ($cp -lt 0x80) { continue }
    $lo = $cp -band 0xFF
    $hi = ($cp -shr 8) -band 0xFF
    $isFatal = $false
    foreach ($b in @($lo, $hi)) {
        if ($fatalBytes -contains $b) {
            $fatal.Add(("U+{0:X4} '{1}'  -> 0x{2:X2}" -f $cp, $ch, $b))
            $isFatal = $true
        }
    }
    if (-not $isFatal) {
        foreach ($b in @($lo, $hi)) {
            if ($b -lt 0x10) { $warn.Add(("U+{0:X4} '{1}'  -> 0x{2:X2}" -f $cp, $ch, $b)) }
        }
    }
}

if ($warn.Count -gt 0) {
    Write-Host "提示：以下字编码后含 0x00-0x0F 控制字节（0x0B/0x0C/0x0E 在汉化包里大量存在，正常）："
    $warn | Sort-Object -Unique | ForEach-Object { Write-Host "  $_" }
    Write-Host ""
}

if ($fatal.Count -gt 0) {
    Write-Host "中止：以下字编码后会产生 0x00/0x0A/0x0D/0x22/0x5B/0x5C/0x5D，写盘会让本地化整体失效："
    $fatal | Sort-Object -Unique | ForEach-Object { Write-Host "  $_" }
    Write-Host ""
    Write-Host "处理：换个说法绕开这个字。例：工作坊→制造所、会计室→会计所、寺庙→神庙、大学→书院、州议会→地区议会、发展→提升、不→避免、一→单、最→顶、需→零消耗。未写盘。"
    exit 2
}

$text = ($outLines -join "`n")
[System.IO.File]::WriteAllText($OutEncoded, $text, (New-Object System.Text.UTF8Encoding($true)))
Write-Host ("written: {0} ({1} chars)" -f $OutEncoded, $text.Length)
