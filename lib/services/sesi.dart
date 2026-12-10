// lib/services/sesi.dart

import '../data/akun_mahasiswa.dart';
import '../models/matakuliah_model.dart';
import '../models/user_model.dart';

/// Akun yang sedang login beserta data akademiknya.
///
/// Sebelum login, sesi menunjuk akun pertama (akun demo) supaya layar yang
/// dibuka lewat pengujian tetap punya data. Setelah login, seluruh layar
/// membaca data dari akun yang aktif, bukan dari data demo.
class Sesi {
  Sesi._();

  static AkunMahasiswa _aktif = daftarAkun.first;

  static AkunMahasiswa get akun => _aktif;
  static UserModel get profil => _aktif.profil;
  static String get nim => _aktif.profil.nim;

  /// Mata kuliah yang diambil akun aktif (dipakai layar Jadwal).
  static List<MataKuliahModel> get jadwal => _aktif.jadwal;

  /// Isi KRS bawaan akun aktif.
  static List<MataKuliahModel> get krsAwal => _aktif.krsAwal;

  static List<Map<String, dynamic>> get nilai => _aktif.nilai;
  static List<Map<String, dynamic>> get presensi => _aktif.presensi;

  /// Jadikan [akun] sebagai sesi aktif.
  static void masuk(AkunMahasiswa akun) => _aktif = akun;

  /// Kembali ke akun demo setelah logout.
  static void keluar() => _aktif = daftarAkun.first;

  /// Pulihkan sesi dari NIM yang tersimpan saat aplikasi dibuka kembali.
  static void pulihkan(String? nim) {
    if (nim == null || nim.isEmpty) return;
    final akun = akunDenganNim(nim);
    if (akun != null) _aktif = akun;
  }
}
