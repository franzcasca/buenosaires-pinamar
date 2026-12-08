# Exports the debug APK to build/ and, if a phone is plugged in with USB
# debugging on, installs it:
#   powershell -ExecutionPolicy Bypass -File tools\export_android.ps1
# Needs, once, in Godot (Editor > Editor Settings > Export > Android): the
# Android SDK path and the Java SDK path (JDK 17). Signs with the Android
# debug keystore in ~/.android (or $env:GODOT_ANDROID_KEYSTORE_DEBUG_PATH).
# The APK carries content/private/: keep it in the family, don't upload it.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$godot = $env:GODOT_BIN
if (-not $godot) { $godot = "D:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" }
if (-not (Test-Path $godot)) { throw "Godot not found at '$godot'. Set GODOT_BIN." }

if (-not $env:GODOT_ANDROID_KEYSTORE_DEBUG_PATH) {
	$keystore = Join-Path $env:USERPROFILE ".android\debug.keystore"
	if (Test-Path $keystore) {
		$env:GODOT_ANDROID_KEYSTORE_DEBUG_PATH = $keystore
		$env:GODOT_ANDROID_KEYSTORE_DEBUG_USER = "androiddebugkey"
		$env:GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD = "android"
	}
}

New-Item -ItemType Directory -Force "$root\build", "$root\reports" | Out-Null
$apk = "$root\build\buenosaires-pinamar.apk"
$log = "$root\reports\export_android.log"
if (Test-Path $apk) { Remove-Item $apk }
if (Test-Path $log) { Remove-Item $log }

Write-Host "== Export"
$arguments = @("--headless", "--path", "`"$root`"", "--log-file", "`"$log`"", "--export-debug", "Android", "`"$apk`"")
Start-Process -FilePath $godot -ArgumentList $arguments -Wait -NoNewWindow | Out-Null
if (-not (Test-Path $apk)) {
	Get-Content $log | Write-Host
	throw "Export failed: see reports\export_android.log"
}
$size = [math]::Round((Get-Item $apk).Length / 1MB, 1)
Write-Host "ok: build\buenosaires-pinamar.apk ($size MB)"

# The content files must be in the APK (they are not Godot resources).
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead($apk)
$names = $zip.Entries | ForEach-Object { $_.FullName }
$zip.Dispose()
$pck = $names | Where-Object { $_ -like "assets/*" }
Write-Host "Files in assets/: $($pck.Count)"
$missing = @()
foreach ($file in Get-ChildItem "$root\content" -Recurse -File -Include *.json, *.csv) {
	$relative = $file.FullName.Substring("$root\".Length).Replace("\", "/")
	if (-not ($names -contains "assets/$relative")) { $missing += $relative }
}
if ($missing.Count -gt 0) {
	$missing | ForEach-Object { Write-Host "missing: $_" }
	throw "Content missing from the APK"
}
Write-Host "Content files: all in"

$adb = $null
$sdk = @($env:ANDROID_HOME, "C:\Program Files (x86)\Android\android-sdk", "$env:LOCALAPPDATA\Android\Sdk") |
	Where-Object { $_ -and (Test-Path "$_\platform-tools\adb.exe") } | Select-Object -First 1
if ($sdk) { $adb = "$sdk\platform-tools\adb.exe" }
if (-not $adb) {
	Write-Host "adb not found: copy the APK to the phone and install it by hand."
	exit 0
}
# Starts the adb server apart: started by "adb devices" it would inherit
# this script's output and keep a pipe like "| Select-Object" open forever.
$server = Start-Process -FilePath $adb -ArgumentList "start-server" -WindowStyle Hidden -PassThru
$server.WaitForExit(15000) | Out-Null
$devices = & $adb devices | Select-Object -Skip 1 | Where-Object { $_ -match "\tdevice$" }
if (-not $devices) {
	Write-Host "No phone connected (USB debugging): copy the APK to the phone and install it by hand."
	exit 0
}
Write-Host "== Install"
& $adb install -r $apk
