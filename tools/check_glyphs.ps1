# ============================================================================
#  check_glyphs.ps1 - 校验本地化文本里的每个字符是否都能在本机字体里找到字形
#
#  用途：EU4 用位图字体（.fnt + .dds），字形表里没有的字符会被画成空白或方块。
#        中文字体由汉化包提供（zh-hans-*.fnt），收录范围不等于全部 Unicode，
#        所以新写文案后必须跑一遍。
#
#  用法：
#    powershell -File check_glyphs.ps1                                  # 默认查本 mod
#    powershell -File check_glyphs.ps1 -Localisation <yml路径> -Font <fnt路径>
#
#  退出码：0 = 全部有字形；1 = 有缺失
# ============================================================================

param(
    [string]$Localisation = "C:\Users\dengkaile\Desktop\Military Ascension Toolkit\localisation\military_ascension_l_english.yml",
    [string]$Font = "C:\Program Files (x86)\Steam\steamapps\workshop\content\236850\2976470733\gfx\fonts\zh-hans-14.fnt"
)

if (-not (Test-Path $Localisation)) { Write-Host "找不到本地化文件: $Localisation"; exit 1 }
if (-not (Test-Path $Font)) { Write-Host "找不到字体文件: $Font"; exit 1 }

# .fnt 是 BMFont 文本格式，每行 char id=<Unicode 码点> ...
$fontText = [System.IO.File]::ReadAllText($Font, [System.Text.Encoding]::GetEncoding(28591))
$glyphs = New-Object 'System.Collections.Generic.HashSet[int]'
foreach ($m in [regex]::Matches($fontText, 'char id=(\d+)')) {
    [void]$glyphs.Add([int]$m.Groups[1].Value)
}

$text = [System.IO.File]::ReadAllText($Localisation, [System.Text.Encoding]::UTF8)
$missing = @{}
$checked = 0

foreach ($ch in $text.ToCharArray()) {
    $cp = [int]$ch
    if ($cp -lt 0x20) { continue }        # 控制符不参与渲染检查
    if ($cp -lt 0x7F) { continue }        # ASCII 由原版字体覆盖
    $checked++
    if (-not $glyphs.Contains($cp)) {
        $key = "U+{0:X4}" -f $cp
        if (-not $missing.ContainsKey($key)) { $missing[$key] = $ch }
    }
}

Write-Host ("字体字形数: {0}" -f $glyphs.Count)
Write-Host ("文件: {0}" -f $Localisation)
Write-Host ("非 ASCII 字符出现次数: {0}" -f $checked)
Write-Host ""

if ($missing.Count -eq 0) {
    Write-Host "PASS - 所有字符都有字形"
    exit 0
}

Write-Host ("FAIL - {0} 个字符没有字形:" -f $missing.Count)
foreach ($k in ($missing.Keys | Sort-Object)) {
    Write-Host ("  {0}  '{1}'" -f $k, $missing[$k])
}
exit 1
