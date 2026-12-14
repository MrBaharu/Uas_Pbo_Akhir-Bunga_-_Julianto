# Menyesuaikan file Android hasil "flutter create".
$ErrorActionPreference = 'Stop'

# 1) minSdk 26 (dibutuhkan tflite_flutter) pada build.gradle(.kts)
foreach ($f in @('android\app\build.gradle.kts', 'android\app\build.gradle')) {
  if (Test-Path $f) {
    $t = Get-Content $f -Raw
    $t = $t -replace 'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 26'
    $t = $t -replace 'minSdkVersion\s+flutter\.minSdkVersion', 'minSdkVersion 26'
    [System.IO.File]::WriteAllText((Resolve-Path $f), $t, (New-Object System.Text.UTF8Encoding($false)))
  }
}

# 2) Izin INTERNET (wajib untuk Firebase pada build release) + nama aplikasi
$m = 'android\app\src\main\AndroidManifest.xml'
$x = Get-Content $m -Raw
if ($x -notmatch 'android.permission.INTERNET') {
  $x = $x -replace '<application', ('<uses-permission android:name="android.permission.INTERNET"/>' + "`r`n    " + '<application')
}
$x = $x -replace 'android:label="[^"]*"', 'android:label="UAS PBO"'
[System.IO.File]::WriteAllText((Resolve-Path $m), $x, (New-Object System.Text.UTF8Encoding($false)))
Write-Host 'Konfigurasi Android selesai.'
