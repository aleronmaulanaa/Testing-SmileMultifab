# 📱 Flutter Project – Git Workflow & Aturan Kolaborasi

Dokumen ini dibuat sebagai **panduan resmi kerja tim** agar pengembangan aplikasi Flutter berjalan **rapi, aman, dan minim konflik**.

> **Wajib dibaca dan dipahami oleh seluruh collaborator sebelum mulai coding.**

---

## 🎯 Tujuan Workflow Ini

* Menjaga branch `main` **selalu stabil & siap rilis**
* Menghindari konflik kode dan crash aplikasi
* Memudahkan kolaborasi dan review
* Membuat histori Git rapi dan mudah dipahami

---

## 🌳 Struktur Branch

```text
main        → STABLE / RELEASE
│
└── dev     → INTEGRATION / TESTING
    ├── feature/home
    └── feature/attendance
```

### Fungsi tiap branch

| Branch      | Fungsi                                    |
| ----------- | ----------------------------------------- |
| `main`      | Versi paling stabil, siap rilis / demo    |
| `dev`       | Tempat integrasi & testing gabungan fitur |
| `feature/*` | Pengembangan 1 fitur spesifik             |

---

## 🧱 Aturan Branch `main` (PONDASI)

Branch `main` dianggap sebagai **kontrak tim**.

### ✅ Yang BOLEH dilakukan di `main`

* Setup dependency global (`pubspec.yaml` & `pubspec.lock`)
* Menentukan **struktur folder final**
* Setup awal `main.dart` (root app, theme, routing, provider)

### ❌ Yang TIDAK BOLEH dilakukan di `main`

* Implementasi fitur (Home / Attendance)
* Logic UI halaman fitur
* Eksperimen atau testing

---

## 📁 Struktur Folder (FINAL)

```text
lib/
├── core/           # routing, constants, utils
├── features/
│   ├── home/       # fitur Home
│   └── attendance/ # fitur Attendance
├── screens/        # screen wrapper
├── services/
├── main.dart
```

⚠️ **Aturan keras**:

* ❌ Jangan rename folder tanpa diskusi
* ❌ Jangan hapus folder milik fitur lain

---

## 🚪 Aturan `main.dart`

`main.dart` adalah **ROOT aplikasi**, bukan tempat fitur.

### ✅ Boleh di `main.dart`

* `runApp()`
* `MaterialApp`
* Theme
* Routing (mengarah ke file router)

### ❌ Tidak boleh di `main.dart`

* Logic Home
* Logic Attendance
* UI fitur

📌 Routing HARUS dipisah ke file khusus, misalnya:

```text
lib/core/routes/app_router.dart
```

---

## 🔧 Dependency Management (PENTING)

### Aturan Wajib

* ✔ **SELALU commit `pubspec.yaml` DAN `pubspec.lock`**
* ✔ Setelah ubah dependency, jalankan `flutter pub get`
* ✔ Dependency baru HARUS lewat PR

### Cara menambah dependency

Boleh:

* `flutter pub add nama_package`
* Edit manual `pubspec.yaml`

Asal:

* `pubspec.lock` ikut ter-commit

---

## 🔀 Alur Kerja Fitur (WAJIB)

### Contoh: fitur Attendance

```text
feature/attendance
    ↓ Pull Request
 dev (testing & integrasi)
    ↓ Pull Request
 main (stable)
```

❌ DILARANG:

* Merge langsung ke `main`
* `git pull feature/*` ke `main`

---

## 🔄 Sinkronisasi Kode & Dependency

### Mengambil update dari `main`

```bash
git checkout feature/home
git pull origin main
```

✔ Kode fitur sendiri TIDAK hilang
✔ Dependency dari `main` ikut masuk

---

### Mengambil update dari `dev`

```bash
git checkout feature/home
git pull origin dev
```

📌 Digunakan jika:

* Dependency baru masih diuji
* Belum masuk `main`

---

## 🚫 Aturan Pull Antar Feature

❌ **TIDAK BOLEH**:

```bash
git pull origin feature/attendance
```

Alasan:

* Mengacaukan isolasi fitur
* History Git jadi kotor
* Sulit review & rollback

✔ Integrasi fitur **SELALU lewat `dev`**

---

## 🧠 Penjelasan Perintah Git Penting

### `git checkout <branch>`

➡ Pindah branch (TIDAK ambil update remote)

### `git pull origin <branch>`

➡ Ambil update dari remote dan merge ke branch aktif

📌 `checkout` ≠ `pull`

---

## 🧪 Testing & Checklist Sebelum Merge

Sebelum PR ke `main`:

* ✔ `flutter pub get`
* ✔ `flutter analyze`
* ✔ App bisa dijalankan
* ✔ Tidak rename / hapus folder inti

---

## 🔑 Aturan Emas (WAJIB DIINGAT)

> * Feature tidak boleh saling menarik
> * Integrasi selalu lewat `dev`
> * `main` harus selalu stabil
> * Branch tidak menghapus kode, kecuali disuruh

---

## ✨ Penutup

Workflow ini dibuat untuk:

* Menghindari konflik
* Menjaga stabilitas aplikasi
* Membuat kerja tim lebih profesional

Jika ragu, **diskusikan dulu sebelum merge atau rename apa pun**.

🚀 Selamat ngoding & semoga project berjalan lancar!
