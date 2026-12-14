# UAS PBO — Aplikasi Gabungan (Flutter)

Disusun dan dikerjakan oleh: **Bunga Pratisha** & **Julianto Baharu T. S.**

Login Firebase → Menu Utama dengan 3 tombol:

| Menu | Isi | Sumber |
|---|---|---|
| Computer Vision | Deteksi bahasa isyarat (a, b, ilu) dengan TFLite | Praktikum 8 |
| Firebase (CRUD) | Elektro: Dashboard, Riwayat, Tambah (Firestore) | Praktikum 10 |
| SQLite | Quizify PBO (sqflite) dengan dua peran: **Pengguna** (kuis, riwayat, profil) dan **Admin** (dashboard, soal, akun) | flutter_quiz_pbo |

Setiap modul punya tombol panah kembali (kiri atas) menuju Menu Utama.
Hanya ada satu login, yaitu sebelum masuk aplikasi.

## Penyusun
* **Bunga Pratisha**
* **Julianto Baharu T. S.**

## Cara menjalankan

1. Salin file model Anda ke `assets/best.tflite`
   (dan ganti `assets/labels.txt` bila urutan kelasnya berbeda).
2. Jalankan `setup_windows.bat` (Windows) atau `./setup_unix.sh` (macOS/Linux).
   Script ini membuat folder `android/` dengan package `com.polman.elektro`,
   memasang minSdk 26 + izin INTERNET, lalu `flutter pub get`.
3. `flutter run`

## Login
Gunakan akun yang sudah ada di Firebase Authentication project `elektro-827ce`
(mis. `tes1@elektro.com`), atau tekan **Daftar** untuk membuat akun baru.

## Struktur
```
lib/
├── main.dart, firebase_options.dart
├── app/            # login, menu utama, auth gate
├── core/           # ModuleBackButton
└── modules/
    ├── computer_vision/
    ├── firebase_crud/
    └── sqlite_quiz/
```