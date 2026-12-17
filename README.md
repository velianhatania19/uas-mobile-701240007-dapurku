# DapurKu — Aplikasi Manajemen Resep Masakan Pribadi

**DapurKu** adalah aplikasi mobile berbasis **Flutter** dan **SQLite** (*offline-first*) untuk mencatat, mengelola, mencari, dan menyesuaikan porsi resep masakan rumahan dengan antarmuka Material 3 yang hangat dan responsif.

> **Masalah yang diselesaikan:** Resep masakan keluarga maupun catatan masakan pribadi sering tercecer di buku tulis, chat, atau catatan ponsel sehingga sulit dicari ulang, tidak terkelompokkan per kategori, dan takaran bahannya harus dihitung manual saat jumlah porsi berubah. **DapurKu** menyatukan semua catatan resep tersebut secara terstruktur, dapat difoto langsung dengan kamera, dilengkapi penyesuaian porsi otomatis, dan tetap dapat diakses tanpa koneksi internet.

---

## Identitas Pengembang

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Velia Nhatania Elvetta |
| **NIM** | 701240007 |
| **Kelas** | SI 5 |
| **Program Studi** | Sistem Informasi — UIN Sulthan Thaha Saifuddin Jambi |
| **Mata Kuliah** | Pemrograman Mobile (SIF65005) — UAS |

---

## Daftar Fitur Utama

1. **Dasbor & Navigasi 4 Tab Utama (`NavigationBar` Material 3)**
   - **Beranda:** Hero banner statistik interaktif, tombol **Acak Menu** (*Inspirasi Masak Hari Ini*), pencarian resep berdasarkan judul atau bahan, dan filter chip (`Semua`, `Favorit`, `Cepat ≤20m`, `Sarapan`, `Makan Siang`, `Makan Malam`, `Camilan`, `Minuman`, `Kue & Dessert`).
   - **Favorit:** Daftar khusus resep favorit dengan *badge* penghitung jumlah favorit secara *real-time*.
   - **Grafik:** Ringkasan statistik interaktif (total resep, persentase favorit, rata-rata waktu masak, resep berfoto), grafik batang per kategori (dapat diketuk untuk memfilter Beranda), dan distribusi durasi memasak.
   - **Tentang:** Informasi aplikasi, teknologi penyimpanan, dan identitas pengembang.
2. **CRUD Lengkap dengan SQLite & Validasi Form**
   - Tambah, lihat, ubah, dan hapus data resep yang tersimpan permanen di **SQLite** (`sqflite`), dilengkapi `AlertDialog` konfirmasi sebelum menghapus data.
   - Dilengkapi **30 resep awal masakan & minuman Indonesia** (5 menu per kategori) serta dukungan *fallback* penyimpanan memori ketika dijalankan di **Flutter Web (`kIsWeb`)**.
3. **Penyesuaian Takaran Porsi Otomatis**
   - Pada halaman **Detail Resep**, pengguna dapat menambah/mengurangi jumlah porsi (`-` / `+`) dan angka takaran pada daftar bahan akan dihitung ulang secara otomatis.
4. **Foto Masakan dari Kamera & Galeri**
   - Mendukung pengambilan foto masakan langsung menggunakan **Kamera** atau **Galeri** (`image_picker`) pada halaman tambah/edit resep, lalu menampilkannya di kartu resep dan halaman detail.
5. **Penanganan State & Pengujian Otomatis**
   - Manajemen *state* lintas halaman menggunakan **Provider** (`RecipeProvider`), menangani kondisi *loading*, *empty*, dan *error*, serta dilengkapi *unit test* & *widget test* (`flutter test`).

---

## Screenshot Aplikasi

> Letakkan file screenshot dari HP ke folder `screenshots/` dengan nama file berikut agar tampil otomatis di GitHub.

| Beranda & Inspirasi Menu | Detail Resep & Atur Porsi | Form Tambah + Kamera |
| :---: | :---: | :---: |
| ![Beranda DapurKu](screenshots/01_beranda.jpg) | ![Detail Resep](screenshots/02_detail_resep.jpg) | ![Form Tambah Resep](screenshots/03_form_resep.jpg) |

| Resep Favorit | Ringkasan & Grafik | Tentang Aplikasi |
| :---: | :---: | :---: |
| ![Resep Favorit](screenshots/04_favorit.jpg) | ![Grafik Statistik](screenshots/05_grafik.jpg) | ![Tentang DapurKu](screenshots/06_tentang.jpg) |

---

## Teknologi, Paket, dan Sumber Aset

- **Framework & Bahasa:** Flutter `3.47.4` (Channel `stable`), Dart `^3.13.3` (Null Safety, Material 3)
- **Database Lokal:** SQLite (`sqflite`) + in-memory fallback untuk Flutter Web (`kIsWeb`)
- **Paket `pub.dev` yang digunakan:**
  - [`provider`](https://pub.dev/packages/provider) (`^6.1.6`) — *State management* lintas halaman
  - [`sqflite`](https://pub.dev/packages/sqflite) (`^2.4.6`) — Penyimpanan database SQLite lokal
  - [`path`](https://pub.dev/packages/path) (`^1.9.1`) — Manajemen jalur direktori database & gambar
  - [`image_picker`](https://pub.dev/packages/image_picker) (`^1.2.4`) — Akses kamera dan galeri untuk foto masakan
  - [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) (`^1.0.8`) — Ikon standar Flutter
- **Sumber Ikon & Aset Visual:**
  - Ikon antarmuka menggunakan **Material Icons** bawaan Flutter SDK (`uses-material-design: true`).
  - Ikon aplikasi (`ic_launcher.png`) dibuat secara khusus untuk **DapurKu** (ikon panci hangat bergradasi terakota-oranye).

---

## Cara Menjalankan Proyek

1. **Clone repositori ini:**
   ```bash
   git clone https://github.com/velianhatania19/uas-mobile-701240007-dapurku.git
   cd uas-mobile-701240007-dapurku
   ```
2. **Unduh seluruh dependensi:**
   ```bash
   flutter pub get
   ```
3. **Jalankan analisis kode dan pengujian:**
   ```bash
   flutter analyze
   flutter test
   ```
4. **Jalankan aplikasi di HP Android atau Chrome:**
   ```bash
   flutter run
   ```
   *(Catatan: Pada Android, pastikan USB Debugging aktif dan izinkan akses kamera saat menggunakan fitur foto resep).*
5. **Build APK Release:**
   ```bash
   flutter build apk --release
   ```

---

## Tautan Unduh APK & Video Penjelasan

- **APK Release (`v1.0.0`):** [Unduh `DapurKu_701240007_v1.0.0.apk` di GitHub Releases](https://github.com/velianhatania19/uas-mobile-701240007-dapurku/releases/tag/v1.0.0)
- **Video Penjelasan Aplikasi (8–12 Menit):** *(Tambahkan tautan YouTube Unlisted / Google Drive setelah video diunggah)*
