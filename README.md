# Abot-Chat (Abot Responsi)

Abot-Chat adalah aplikasi chatbot sederhana dengan **Flutter** sebagai aplikasi
klien dan **PHP** sebagai backend API. Aplikasi mengirim pertanyaan ke server,
kemudian server mencocokkannya dengan basis pengetahuan di `data.json` dan
mengembalikan jawaban dalam format JSON.

> Backend PHP pada panduan ini dijalankan secara lokal untuk pengembangan.
> Server bawaan `php -S` bukan server produksi.

## Fitur

- Mengirim pesan dan menerima jawaban dari API PHP.
- Mengedit pesan pengguna dan meminta jawaban baru berdasarkan teks yang diedit.
- Menyalin pesan pengguna maupun jawaban bot.
- Riwayat percakapan disimpan secara lokal di perangkat.
- Membuka percakapan lama, memulai percakapan baru, dan menghapus riwayat.
- Tema terang/gelap yang pilihannya disimpan secara lokal.
- Saran pertanyaan awal untuk mempermudah mencoba chatbot.

## Teknologi

- Flutter dan Dart untuk aplikasi klien.
- PHP untuk HTTP API.
- JSON (`data.json`) sebagai basis pengetahuan.
- `http` untuk request API dan `shared_preferences` untuk menyimpan preferensi
  tema serta riwayat percakapan pada perangkat.

## Struktur proyek

```text
abot-responsi/
├── lib/
│   ├── config/
│   │   └── app_config.dart          # URL API dan API key klien
│   ├── models/
│   │   └── chat_message.dart        # Model pesan
│   ├── pages/
│   │   └── chat_page.dart           # UI chat, riwayat, kirim/edit pesan
│   ├── services/
│   │   └── chat_api_service.dart    # Request HTTP ke backend
│   ├── widgets/
│   │   └── chat_bubble.dart         # Tampilan gelembung pesan
│   └── main.dart                    # Entry point dan tema aplikasi
├── android/                         # Proyek platform Android
├── ios/                             # Proyek platform iOS
├── web/                             # Proyek platform web
├── windows/                         # Proyek platform Windows
├── linux/                           # Proyek platform Linux
├── macos/                           # Proyek platform macOS
├── index.php                        # Endpoint API PHP
├── funcs.php                        # Fungsi pencocokan pertanyaan
├── data.json                        # Basis pengetahuan chatbot
├── test.php                         # Uji chatbot melalui terminal
├── pubspec.yaml                     # Konfigurasi dan dependensi Flutter
└── README.md
```

## Prasyarat

Pastikan perangkat pengembangan memiliki:

- Flutter SDK yang sesuai dengan batas SDK di `pubspec.yaml`.
- PHP CLI.
- Editor atau IDE yang mendukung Flutter, serta emulator/perangkat jika
  menjalankan aplikasi mobile.

Periksa instalasi Flutter dan PHP:

```bash
flutter --version
flutter doctor
php --version
```

## Menjalankan aplikasi

Jalankan semua perintah dari direktori root proyek, yaitu direktori yang berisi
`pubspec.yaml`, `index.php`, dan `data.json`.

### 1. Jalankan backend PHP

```bash
php -S 0.0.0.0:3000
```

Biarkan terminal ini tetap berjalan. Endpoint API dapat diakses melalui
`http://127.0.0.1:3000/index.php` dari komputer yang menjalankan server.
Menjalankan perintah dari root proyek memastikan PHP dapat menemukan
`index.php`, `funcs.php`, dan `data.json`.

### 2. Pasang dependensi Flutter

Buka terminal kedua di root proyek, lalu jalankan:

```bash
flutter pub get
```

### 3. Jalankan aplikasi Flutter

Pilih perangkat atau emulator yang aktif, lalu jalankan:

```bash
flutter devices
flutter run
```

Untuk menjalankan di target tertentu, gunakan ID yang ditampilkan oleh
`flutter devices`:

```bash
flutter run -d <device-id>
```

## Konfigurasi alamat API

Alamat API dan API key klien diatur di `lib/config/app_config.dart`. Nilai
default proyek:

| Target aplikasi | URL API |
Web	               http://127.0.0.1:3000/index.php
Android Emulator	 http://10.0.2.2:3000/index.php
iOS Simulator     	http://127.0.0.1:3000/index.php
Desktop          	http://127.0.0.1:3000/index.php

Pemecahan masalah
1. Aplikasi tidak dapat terhubung ke server: pastikan server PHP masih berjalan pada port 3000 dan URL di app_config.dart sesuai dengan target aplikasi.
2. Android Emulator tidak dapat mengakses API: gunakan 10.0.2.2, bukan 127.0.0.1, untuk alamat komputer host.
3. Perangkat fisik tidak dapat mengakses API: gunakan IP LAN komputer host, pastikan perangkat berada pada jaringan yang sama, dan periksa firewall.
4. API key tidak valid: samakan nilai key di index.php dan lib/config/app_config.dart.
5. Basis pengetahuan gagal dimuat: jalankan server dari root proyek dan pastikan data.json tersedia serta berisi JSON yang valid.
