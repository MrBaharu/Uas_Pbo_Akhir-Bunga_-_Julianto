@echo off
setlocal
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter tidak ditemukan pada PATH.
  pause
  exit /b 1
)

echo [1/4] Membuat platform Android (package com.polman.elektro)...
call flutter create --org com.polman --project-name elektro --platforms=android .
if errorlevel 1 goto :error

echo [2/4] Menyesuaikan konfigurasi Android...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup_android.ps1"
if errorlevel 1 goto :error

echo [3/4] Mengambil dependency...
call flutter pub get
if errorlevel 1 goto :error

echo [4/4] Selesai. Jalankan aplikasi dengan: flutter run
pause
exit /b 0

:error
echo Proses setup gagal. Periksa pesan kesalahan di atas.
pause
exit /b 1
