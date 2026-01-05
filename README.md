# Testing-SmileMultifab 🚀

Repository ini merupakan lingkungan riset dan pengembangan (R&D) untuk fitur-fitur strategis aplikasi **Smile Multifab** milik Departemen IT PT Multi Fabrindo Gemilang. Fokus utama saat ini adalah penguatan modul Absensi dan sinkronisasi data lintas platform.

## 📋 Notulensi Pengembangan (Update: 5 Januari 2026)

Berdasarkan hasil meeting internal, berikut adalah poin-poin fitur yang sedang dalam tahap pengujian:

### 1. Advanced Location & Security
* **Offline Geolocation:** Riset pengambilan koordinat LatLng saat perangkat tidak memiliki akses internet (GPS Hardware).
* **Geofencing:** Implementasi deteksi radius lokasi kerja (Inside/Outside) melalui koordinat yang ditentukan via API.
* **Integrity Check:** Deteksi penggunaan *Mock Location* (Fake GPS) untuk mencegah kecurangan absensi.

### 2. Synchronization & Local Storage (Offline-First)
* **Local SQL Database:** Implementasi penyimpanan data absensi sementara ke database lokal (SQLite/Floor) saat offline.
* **Auto-Sync:** Mekanisme pengunggahan data dari local storage ke server segera setelah koneksi internet tersedia.

### 3. Communication & Camera
* **Firebase Cloud Messaging (FCM):** Pengujian sistem push notification untuk pengingat absensi atau informasi perusahaan.
* **QR Scan:** Integrasi kamera untuk pemindaian QR Code sebagai validasi tambahan saat presensi.

### 4. Cross-Platform Testing (iOS & API)
* **iOS CRUD Testing:** Uji coba fungsionalitas dasar Create, Read, Update, dan Delete (CRUD) dari perangkat iOS ke API pusat untuk memastikan kompatibilitas antar OS.

## 🛠 Target Kompatibilitas
* **Android:** Fokus pada optimasi untuk perangkat versi lama (Legacy Support). Target `minSdkVersion`: 21 (Android 5.0 Lollipop).
* **iOS:** Testing integrasi API standar.

## 🗂 Struktur Project (Rencana)
- `lib/features/attendance`: Modul lokasi, geofencing, dan QR Scan.
- `lib/features/notifications`: Modul Firebase Cloud Messaging.
- `lib/core/database`: Implementasi SQL Local Storage & Sinkronisasi.