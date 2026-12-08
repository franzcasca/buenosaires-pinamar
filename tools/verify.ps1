# Imports the project, runs the smoke test (failing on any ERROR in its log)
# and the gdUnit4 tests. Run it after every change:
#   powershell -ExecutionPolicy Bypass -File tools\verify.ps1
# Godot comes from $env:GODOT_BIN, or the Steam install by default. The Steam
# build is a GUI program with no console: PowerShell doesn't wait for it and
# sees none of its output, so each run waits on the process and reads the log
# Godot writes with --log-file (reports/, git-ignored).
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$godot = $env:GODOT_BIN
if (-not $godot) { $godot = "D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" }
if (-not (Test-Path $godot)) { throw "Godot not found at '$godot'. Set GODOT_BIN." }
$env:GODOT_BIN = $godot
New-Item -ItemType Directory -Force "$root\reports" | Out-Null

# Runs Godot with the given arguments, waits for it, returns its exit code
# and leaves its log in reports/<name>.log
function Invoke-Godot([string]$name, [string[]]$arguments) {
	$log = "$root\reports\$name.log"
	if (Test-Path $log) { Remove-Item $log }
	$all = @("--path", "`"$root`"", "--log-file", "`"$log`"") + $arguments
	$process = Start-Process -FilePath $godot -ArgumentList $all -Wait -PassThru -NoNewWindow
	return $process.ExitCode
}

Write-Host "== Import"
Invoke-Godot "import" @("--headless", "--import") | Out-Null

Write-Host "== Smoke test"
Invoke-Godot "smoke" @("--headless", "res://tools/smoke/smoke.tscn", "--", "120") | Out-Null
$smoke = Get-Content "$root\reports\smoke.log" -Raw
if (($smoke -match "ERROR") -or ($smoke -notmatch "SMOKE OK")) {
	Write-Host $smoke
	throw "Smoke test failed"
}
Write-Host "ok"

Write-Host "== Unit tests"
$code = Invoke-Godot "tests" @("--headless", "-s", "res://addons/gdUnit4/bin/GdUnitCmdTool.gd", "-a", "res://test", "--ignoreHeadlessMode")
$tests = Get-Content "$root\reports\tests.log" -Raw
if ($code -ne 0) {
	Write-Host $tests
	throw "Unit tests failed ($code)"
}
($tests -split "`n") | Where-Object { $_ -match "Overall Summary|Executed test" } | ForEach-Object { Write-Host $_.Trim() }
Write-Host "== All checks passed"
