 
# StokKita

**Aplikasi Pengelolaan Stok Barang Toko Pakaian Berbasis Mobile**

StokKita merupakan aplikasi mobile yang dikembangkan untuk membantu pengelolaan persediaan barang pada toko pakaian. Aplikasi ini memudahkan pengguna dalam mencatat produk, mengelola stok masuk dan keluar, serta memantau riwayat perubahan stok.

## Identitas Pengembang

| Keterangan | Informasi |
|---|---|
| Nama | Akbar Ramadhan |
| NIM | 701240020 |
| Kelas | 5A |
| Program Studi | Sistem Informasi |
| Universitas | UIN Sultan Thaha Saifuddin Jambi |
| Mata Kuliah | Pemrograman Mobile |

## Fitur Aplikasi

- **Dashboard:** Menampilkan ringkasan jumlah produk, total stok, stok menipis, dan kategori.
- **Manajemen Produk:** Menambahkan, melihat, mengubah, dan menghapus produk.
- **Kategori Produk:** Mengelompokkan produk berdasarkan kategori.
- **Pencarian Produk:** Mencari produk berdasarkan nama.
- **Filter Kategori:** Menampilkan produk berdasarkan kategori.
- **Stok Masuk:** Mencatat penambahan persediaan barang.
- **Stok Keluar:** Mencatat pengurangan persediaan barang.
- **Riwayat Stok:** Melihat catatan perubahan stok.
- **Penyimpanan Lokal:** Menyimpan data menggunakan SQLite.

## Teknologi yang Digunakan

- Flutter
- Dart
- SQLite
- Provider
- Material UI
- Android Studio
- Visual Studio Code

## Struktur Folder

```text
lib/
├── database/
│   └── database_helper.dart
├── models/
│   ├── category.dart
│   ├── product.dart
│   └── product_variant.dart
├── providers/
│   ├── category_provider.dart
│   └── product_provider.dart
├── screens/
│   ├── product_screens.dart
│   ├── product_form_screen.dart
│   ├── product_detail_screen.dart
│   ├── product_edit_screen.dart
│   ├── stock_screen.dart
│   └── stock_history_screen.dart
└── main.dart
```

## Screenshots

### 1. Dashboard
![Dashboard](01-Dashboard.jpg)

### 2. Daftar Produk
![Daftar Produk](02-DaftarProduk.jpg)

### 3. Tambah Produk
![Tambah Produk](03-TambahProduk.jpg)

### 4. Detail Produk
![Detail Produk](04-DetailProduk.jpg)

### 5. Manajemen Stok
![Manajemen Stok](05-Manajemen Stok.jpg)

### 6. Riwayat Stok
![Riwayat Stok](06-RiwayatStok.jpg)

### 7. Edit Produk
![Edit Produk](07-EditProduk.jpg)

## Cara Menjalankan Aplikasi

1. Pastikan Flutter SDK dan Dart sudah terpasang.
2. Clone repository:

```bash
git clone https://github.com/myscrrr/uas-mobile-701240020-stokkita.git
```

3. Masuk ke direktori project:

```bash
cd uas-mobile-701240020-stokkita
```

4. Install dependencies:

```bash
flutter pub get
```

5. Jalankan aplikasi:

```bash
flutter run
```

## Build APK

Untuk membuat APK release, jalankan:

```bash
flutter build apk --release
```

File APK akan tersedia di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Link Pengumpulan

- **Repository GitHub:** https://github.com/myscrrr/uas-mobile-701240020-stokkita
- **APK Release:** [Download StokKita v1.0.0](https://github.com/myscrrr/uas-mobile-701240020-stokkita/releases/tag/v1.0.0)
- **Video Presentasi:** [Watch Video Presentasi StokKita](https://drive.google.com/file/d/1rUsYDVOYzJ54lAsPovbJPnP947Oc-2xy/view?usp=drivesdk)

## Penutup

StokKita dikembangkan sebagai proyek Ujian Akhir Semester mata kuliah Pemrograman Mobile. Aplikasi ini diharapkan dapat membantu proses pencatatan dan pengelolaan persediaan barang pada toko pakaian agar lebih terorganisir.
