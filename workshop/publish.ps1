<#
    Province Ascension Toolkit - Steam Workshop publisher (private / unlisted)

    Usage:
        powershell -ExecutionPolicy Bypass -File .\publish.ps1

    What it does:
      1. makes sure steamcmd.exe exists (downloads the official Valve zip if not)
      2. generates a workshop_build_item VDF with absolute paths for THIS machine
      3. calls: steamcmd +login <account> +workshop_build_item <vdf> +quit
      4. prints the published file id so later updates can reuse it

    Notes:
      - appid 236850 = Europa Universalis IV
      - visibility 2 = private, 3 = unlisted, 1 = friends only, 0 = public
      - first run asks for the Steam password + Steam Guard code in the console;
        steamcmd caches the session afterwards
      - after the first successful upload, put the returned id into
        workshop\publishedfileid.txt so updates patch the same item instead of
        creating a new one
#>

[CmdletBinding()]
param(
    [string]$Account,
    [ValidateSet(0,1,2,3)][int]$Visibility = 2,
    [string]$Title = 'Province Ascension Toolkit',
    [string]$SteamCmdDir = "$env:USERPROFILE\steamcmd"
)

$ErrorActionPreference = 'Stop'

$modDir   = Split-Path -Parent $PSScriptRoot          # ...\mod\province_ascension
$thumb    = Join-Path $modDir 'thumbnail.png'
$idFile   = Join-Path $PSScriptRoot 'publishedfileid.txt'
$steamCmd = Join-Path $SteamCmdDir 'steamcmd.exe'

if (-not (Test-Path $modDir))   { throw "mod folder not found: $modDir" }
if (-not (Test-Path $thumb))    { throw "thumbnail not found: $thumb" }

# ---------------------------------------------------------------- steamcmd ----
if (-not (Test-Path $steamCmd)) {
    Write-Host "[*] steamcmd not found, downloading official Valve build..."
    New-Item -ItemType Directory -Force -Path $SteamCmdDir | Out-Null
    $zip = Join-Path $env:TEMP 'steamcmd.zip'
    Invoke-WebRequest -Uri 'https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip' -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $SteamCmdDir -Force
    Remove-Item $zip -Force
    Write-Host "[+] steamcmd installed: $steamCmd"
}

# ------------------------------------------------------------------- paths ----
$modPath    = ($modDir  -replace '\\','/')
$thumbPath  = ($thumb   -replace '\\','/')
$publishedId = '0'
if (Test-Path $idFile) {
    $publishedId = (Get-Content $idFile -Raw).Trim()
    if (-not $publishedId) { $publishedId = '0' }
}

$vdfPath = Join-Path $PSScriptRoot 'workshop_build_item.vdf'
$vdf = @"
"workshopitem"
{
	"appid"				"236850"
	"publishedfileid"	"$publishedId"
	"contentfolder"		"$modPath"
	"previewfile"		"$thumbPath"
	"visibility"		"$Visibility"
	"title"				"$Title"
	"description"		"Development + automatic construction for EU4 1.37.x.\n\nProvince panel: raise base tax / production / manpower by +100, or set all three to 9999 (gold + monarch power).\nCountry decisions: nationwide +100 / 9999 for your core provinces, plus manual construction passes.\nA monthly pass builds every building chain in your core provinces, each building paid at its own cost."
	"changenote"		"1.1.0"
}
"@
[IO.File]::WriteAllText($vdfPath, $vdf, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "[*] VDF written: $vdfPath"
Get-Content $vdfPath | Write-Host

# ------------------------------------------------------------------ upload ----
if (-not $Account) { $Account = Read-Host "Steam account name (must own EU4)" }

Write-Host "[*] starting steamcmd, enter password / Steam Guard in this console..."
& $steamCmd +login $Account +workshop_build_item $vdfPath +quit

Write-Host ""
Write-Host "[*] done. If the upload succeeded, steamcmd printed a published file id above."
Write-Host "    Save it to $idFile so the next run updates the same item:"
Write-Host "    '<id>' | Set-Content '$idFile'"
