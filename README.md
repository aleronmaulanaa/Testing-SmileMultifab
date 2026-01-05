# Testing-SmileMultifab 🚀

Repository ini digunakan sebagai lingkungan pengujian (sandbox) untuk pengembangan dan pembenahan fitur **Absensi** pada aplikasi **Smile Multifab** milik Departemen IT PT Multi Fabrindo Gemilang.

## 📋 Fokus Pengembangan
Berdasarkan hasil meeting tanggal 5 Januari 2026, fokus riset pada repository ini meliputi:

1. **Geographic Location (Offline/Online):**
   - Eksperimen pengambilan koordinat LatLng dalam kondisi perangkat *offline*.
   - Optimasi akurasi lokasi menggunakan metode *online* sebagai fallback.

2. **Geofencing & Radius Check:**
   - Implementasi API untuk mendeteksi apakah pengguna berada di dalam atau di luar radius lokasi kerja yang ditentukan.

3. **Security (Mock Location Detection):**
   - Pengembangan modul untuk mendeteksi penggunaan aplikasi Fake GPS (Mock Location) guna menjaga integritas data absensi.

4. **Notification System:**
   - Implementasi **Firebase Cloud Messaging (FCM)** untuk pengiriman push notification secara real-time ke perangkat pengguna.

5. **Legacy Support:**
   - Penentuan dan pengujian kompatibilitas pada versi Android lama agar aplikasi tetap berjalan stabil di berbagai perangkat karyawan.

## 🛠 Teknologi yang Digunakan
- **Language:** Kotlin/Java (sesuaikan dengan proyekmu)
- **Service:** Google Play Services Location API
- **Cloud:** Firebase Cloud Messaging (FCM)
- **Tools:** Android Studio

## 📌 Catatan Penting
Aplikasi ini merupakan bagian dari ekosistem manajemen perusahaan dan logistik terintegrasi PT Multi Fabrindo Gemilang.