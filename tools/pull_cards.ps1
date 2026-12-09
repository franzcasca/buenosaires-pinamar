# Downloads the Tarjetas and Cartas tabs of the ideas sheet, published on
# the web as CSV, into content/private/tarjetas.csv and cartas.csv, byte
# for byte. The links are "tarjetas" and "cartas" in
# content/private/ideas.json. Google takes a few minutes to update what it
# publishes, so -Expect waits until these ids are in the download (and
# -Missing until these are gone), checking every 30 seconds:
#   powershell -ExecutionPolicy Bypass -File tools\pull_cards.ps1 -Expect suerte-028,atajo
# Run tools\verify.ps1 after it: the smoke test checks every row.
param(
	[string]$Expect = "",
	[string]$Missing = "",
	[int]$Minutes = 10
)
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = Split-Path -Parent $PSScriptRoot
$private = Join-Path $root "content\private"
$config = Get-Content (Join-Path $private "ideas.json") -Raw -Encoding UTF8 | ConvertFrom-Json
# File name to the column its header must have, besides id
$files = [ordered]@{ "tarjetas" = "lista"; "cartas" = "nombre" }
$expected = @($Expect -split "[,\s]+" | Where-Object { $_ })
$gone = @($Missing -split "[,\s]+" | Where-Object { $_ })
$temp = Join-Path ([IO.Path]::GetTempPath()) "pull_cards"
New-Item -ItemType Directory -Force $temp | Out-Null

# Downloads one tab to the temp folder and returns its text; throws when
# the link is missing or what comes is not that tab as CSV
function Get-Tab([string]$name, [string]$column) {
	$url = $config.$name
	if (-not $url) { throw "No '$name' link in content/private/ideas.json" }
	$file = Join-Path $temp "$name.csv"
	Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing
	$text = [IO.File]::ReadAllText($file, [Text.Encoding]::UTF8)
	$header = ($text -split "`n")[0].Trim().ToLower() -split ","
	if (($header -notcontains "id") -or ($header -notcontains $column)) {
		throw "'$name' did not come as CSV with id and $column (is the tab published as CSV?)"
	}
	return $text
}

# Whether an id starts a row of the text
function Test-Id([string]$text, [string]$id) {
	return $text -match "(?m)^$([regex]::Escape($id)),"
}

$deadline = (Get-Date).AddMinutes($Minutes)
while ($true) {
	$texts = @{}
	foreach ($name in $files.Keys) { $texts[$name] = Get-Tab $name $files[$name] }
	$all = $texts.Values -join "`n"
	$waiting = @($expected | Where-Object { -not (Test-Id $all $_) }) + @($gone | Where-Object { Test-Id $all $_ })
	if ($waiting.Count -eq 0) { break }
	if ((Get-Date) -gt $deadline) {
		throw "After $Minutes minutes Google still publishes the old version (waiting for: $($waiting -join ', '))"
	}
	Write-Host "Google still publishes the old version (waiting for: $($waiting -join ', ')); trying again in 30 s"
	Start-Sleep -Seconds 30
}

foreach ($name in $files.Keys) {
	Copy-Item (Join-Path $temp "$name.csv") (Join-Path $private "$name.csv") -Force
	# Without its .import, Godot takes a CSV for a translation
	$import = Join-Path $private "$name.csv.import"
	if (-not (Test-Path $import)) { Copy-Item (Join-Path $root "content\$name.csv.import") $import }
	$rows = @($texts[$name] -split "`n" | Where-Object { $_ -match "^[^,\s]+," }).Count - 1
	Write-Host "content/private/$name.csv: $rows rows"
}
