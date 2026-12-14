#!/usr/bin/env bash
set -e
command -v flutter >/dev/null 2>&1 || { echo "Flutter tidak ditemukan pada PATH."; exit 1; }

echo "[1/4] Membuat platform Android (package com.polman.elektro)..."
flutter create --org com.polman --project-name elektro --platforms=android .

echo "[2/4] Menyesuaikan konfigurasi Android..."
for f in android/app/build.gradle.kts android/app/build.gradle; do
  if [ -f "$f" ]; then
    sed -i.bak -E 's/minSdk[[:space:]]*=[[:space:]]*flutter\.minSdkVersion/minSdk = 26/; s/minSdkVersion[[:space:]]+flutter\.minSdkVersion/minSdkVersion 26/' "$f"
    rm -f "$f.bak"
  fi
done
M=android/app/src/main/AndroidManifest.xml
if ! grep -q "android.permission.INTERNET" "$M"; then
  sed -i.bak 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$M"
  rm -f "$M.bak"
fi
sed -i.bak -E 's/android:label="[^"]*"/android:label="UAS PBO"/' "$M"
rm -f "$M.bak"

echo "[3/4] Mengambil dependency..."
flutter pub get

echo "[4/4] Selesai. Jalankan aplikasi dengan: flutter run"
