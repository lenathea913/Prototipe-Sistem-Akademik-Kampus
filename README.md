# KampusKu — Prototipe Sistem Akademik Kampus

Aplikasi sistem informasi akademik cross-platform untuk mahasiswa, dibangun dengan **Flutter**.

**Judul:** Prototipe Sistem Akademik Kampus Flutter dengan Arsitektur Offline-First

## Cara Instalasi

### 1. Siapkan alat yang dibutuhkan

| Alat | Versi | Keterangan |
|---|---|---|
| Flutter SDK | 3.0 atau lebih baru | Wajib. Unduh di <https://docs.flutter.dev/get-started/install> |
| Dart | ikut Flutter SDK | Tidak perlu dipasang terpisah |
| Android Studio | versi terbaru | Untuk emulator Android dan Android SDK |
| Git | versi terbaru | Untuk mengunduh kode |

Cek Flutter sudah terpasang:

```bash
flutter doctor
```

Semua tanda centang hijau pada bagian yang Anda pakai (Android atau Windows) berarti siap. Jika ada tanda silang, ikuti saran perintah yang ditampilkan.

### 2. Unduh kode

```bash
git clone https://github.com/lenathea913/Prototipe-Sistem-Akademik-Kampus.git
cd Prototipe-Sistem-Akademik-Kampus
```

Atau tekan tombol **Code → Download ZIP** di GitHub, lalu ekstrak foldernya.

### 3. Pasang dependensi

```bash
flutter pub get
```

Perintah ini mengunduh semua pustaka pada `pubspec.yaml` (`provider`, `http`, `shared_preferences`, `google_fonts`, `flutter_svg`, `intl`, `pull_to_refresh`, `fl_chart`).

### 4. Jalankan aplikasi

Pilih salah satu target:

```bash
flutter run -d windows    # aplikasi desktop Windows
flutter run -d chrome     # browser Chrome
flutter run               # perangkat/emulator yang terdeteksi
```

Di Windows, Anda juga bisa menjalankan `start.bat` dengan klik dua kali. Berkas itu memeriksa Flutter, menjalankan `flutter pub get`, lalu menanyakan target (Windows, Chrome, Edge, atau otomatis).

Untuk emulator Android: buka **Android Studio → Device Manager → Create Device**, pilih model ponsel dan sistem Android, lalu tekan **Run**. Sesudah emulator hidup, jalankan `flutter run`.

### 5. Bangun APK untuk ponsel Android

```bash
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Salin berkas itu ke ponsel, lalu pasang (izinkan "install dari sumber tidak dikenal"). Atau pasang langsung lewat kabel:

```bash
flutter install
```

APK yang sudah jadi juga tersedia di repositori ini: **`release/app-release.apk`** (sekitar 51 MB), dibangun dari kode terbaru di branch `master`. Unduh berkas itu langsung dari GitHub, lalu pasang di ponsel. Nilai SHA-1 berkasnya ada di `release/app-release.apk.sha1`; cocokkan dengan perintah `sha1sum app-release.apk` bila ingin memastikan unduhan tidak rusak.

> Catatan build Windows: `android/gradle.properties` menyetel `kotlin.incremental=false` karena cache incremental Kotlin plugin `shared_preferences_android` gagal ditutup pada Windows dan menggagalkan `assembleRelease`.

### 6. Masuk ke aplikasi

Aplikasi berjalan tanpa server (mode prototipe). Data akun ada di `lib/data/akun_mahasiswa.dart`, dan setiap akun punya jadwal, KRS, nilai, serta presensi sendiri. Ketuk salah satu akun di layar login untuk mengisi form otomatis.

| NIM | Sandi | Nama | Program Studi | Isi |
|---|---|---|---|---|
| `00000000` | `demo12345` | Mahasiswa Demo | Teknik Informatika | Semua mata kuliah semester 5, KRS kosong |
| `23181001` | `rizky12345` | Rizky Pratama | Sistem Informasi | 5 mata kuliah (13 SKS), KRS terisi |
| `23181002` | `nadia12345` | Nadia Rahmawati | Teknik Informatika | 6 mata kuliah (18 SKS), KRS terisi |

Nama dan NIM di atas adalah data fiktif untuk prototipe. KRS tiap akun disimpan terpisah (`krs_terpilih_v1_<NIM>`), jadi pilihan satu mahasiswa tidak menimpa yang lain.

## Fitur

| Fitur | Deskripsi |
|---|---|
| Login | Autentikasi dengan validasi form (NIM min. 8 karakter, sandi wajib). Mode prototipe: autentikasi lokal saat backend tidak terjangkau. |
| Beranda | Sapaan pengguna, ringkasan SKS (diambil / sisa kuota / jumlah matkul / batas), menu utama, jadwal hari ini, ringkasan kehadiran, pintasan presensi. |
| Jadwal | Daftar jadwal mingguan dengan filter per hari (chip) dan kondisi kosong. |
| KRS | Pengisian KRS dengan batas **24 SKS**, deteksi **bentrok jadwal**, cek duplikat, simpan/kosongkan (dengan konfirmasi). |
| Nilai | IPK, total SKS, dan rincian nilai per mata kuliah (Tugas 30% / UTS 30% / UAS 40%) yang dapat dibuka. |
| Presensi | Riwayat presensi dua pekan terakhir dengan warna+ikon per status (Hadir, Terlambat, Alpha, Izin, Sakit). |
| Profil | Data mahasiswa, menu Pengaturan/Bantuan/Tentang, logout dengan dialog konfirmasi. |

## Tangkapan Layar

Aplikasi memakai akun demo Rizky Pratama (NIM `23181001`) pada gambar di bawah ini.

| Login | Beranda |
|---|---|
| <img src="screenshots/01-login.png" width="300" alt="Layar login"> | <img src="screenshots/02-beranda.png" width="300" alt="Layar beranda"> |

| Jadwal | KRS |
|---|---|
| <img src="screenshots/03-jadwal.png" width="300" alt="Layar jadwal"> | <img src="screenshots/04-krs.png" width="300" alt="Layar KRS"> |

| Nilai | Presensi |
|---|---|
| <img src="screenshots/05-nilai.png" width="300" alt="Layar nilai"> | <img src="screenshots/06-presensi.png" width="300" alt="Layar presensi"> |

| Profil |
|---|
| <img src="screenshots/07-profil.png" width="300" alt="Layar profil"> |

## Arsitektur

Pemisahan lapisan mengikuti panduan struktur proyek Flutter — antarmuka, logika, data, dan layanan terpisah:

```
lib/
├── main.dart              # bootstrap, tema, orientasi, home = LoginScreen
├── screens/               # 7 layar (UI + state lokal via StatefulWidget)
├── models/                # MataKuliahModel, UserModel
├── services/
│   ├── api_service.dart   # HTTP ke backend, fallback data lokal (timeout 4 dtk)
│   ├── krs_service.dart   # aturan bisnis KRS: batas SKS, bentrok, duplikat
│   └── sesi.dart          # akun yang sedang login
├── data/
│   ├── katalog_akademik.dart  # 12 mata kuliah Semester 5 + data mahasiswa
│   ├── akun_mahasiswa.dart    # akun demo beserta data akademiknya
│   └── data_lokal.dart        # jadwal/nilai/presensi lokal, login lokal
├── utils/
│   ├── constants.dart     # baseUrl, endpoint, kunci penyimpanan, palet warna
│   └── waktu.dart         # menitDariJam, rentangWaktuBentrok (murni, teruji)
└── widgets/custom_widgets.dart  # MenuCard, InfoCard, ScheduleTile
```

### Keputusan desain penting

- **Offline-first (mode prototipe).** Setiap panggilan `ApiService` mencoba backend pada `AppConstants.baseUrl` dengan timeout 4 detik; bila gagal, memakai `data_lokal.dart` / `katalog_akademik.dart`. Aplikasi tetap penuh fungsi tanpa server.
- **Aturan KRS terpusat di `KrsService`.** Validasi bertingkat: duplikat → tidak dikenal → batas 24 SKS → bentrok jadwal.
- **Bentrok jadwal memakai rentang setengah terbuka** (`waktu.dart`): kelas yang selesai tepat saat kelas lain mulai **tidak** dianggap bentrok.
- **Penyimpanan lokal via `shared_preferences`**: pilihan KRS dipertahankan saat logout.

## Pengujian

```bash
flutter analyze
flutter test
```

| Berkas | Cakupan |
|---|---|
| `test/krs_service_test.dart` | Unit: parsing waktu, deteksi bentrok, aturan & pesan KRS, validitas katalog. |
| `test/widget_test.dart` | Alur inti: login sukses/gagal/validasi, KRS (tambah, batalkan, batas SKS, simpan). |
| `test/tahap4_pengujian_test.dart` | Integrasi: navigasi 5 tab, filter jadwal, layar nilai, logout, pintasan presensi. |

## Ketergantungan utama

`provider`, `http`, `shared_preferences`, `google_fonts`, `flutter_svg`, `intl`, `pull_to_refresh`, `fl_chart`, `cupertino_icons` — seluruhnya umum dan dicantumkan di `pubspec.yaml`.

## Lisensi

Proyek akhir Mobile Programming — penggunaan pustaka/sumber terbuka dicantumkan transparan pada bagian ini dan pada `pubspec.yaml`.
