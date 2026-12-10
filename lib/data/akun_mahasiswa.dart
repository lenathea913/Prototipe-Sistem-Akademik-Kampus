// lib/data/akun_mahasiswa.dart

import '../models/matakuliah_model.dart';
import '../models/user_model.dart';
import 'data_lokal.dart';
import 'katalog_akademik.dart';

/// Satu akun mahasiswa prototipe: identitas, sandi, dan data akademiknya.
///
/// Data disimpan lokal supaya setiap akun langsung punya jadwal, nilai,
/// presensi, dan isi KRS sendiri tanpa perlu backend. Kredensial ditampilkan
/// di layar login agar penguji bisa masuk sebagai mahasiswa mana pun.
class AkunMahasiswa {
  final UserModel profil;
  final String sandi;

  /// Mata kuliah yang diambil semester ini; dipakai layar Jadwal.
  final List<MataKuliahModel> jadwal;

  /// Isi KRS bawaan akun ini (otomatis tersimpan saat pertama kali login).
  final List<MataKuliahModel> krsAwal;

  final List<Map<String, dynamic>> nilai;

  /// Keterangan: `presensi` dihitung saat dibuat, mengikuti jadwal akun.
  final List<Map<String, dynamic>> presensi;

  const AkunMahasiswa({
    required this.profil,
    required this.sandi,
    required this.jadwal,
    required this.krsAwal,
    required this.nilai,
    required this.presensi,
  });
}

/// Nilai akhir per mata kuliah untuk akun selain demo.
///
/// Komponennya dibangkitkan dari kode mata kuliah + [geser] supaya setiap akun
/// punya angka berbeda tetapi tetap sama setiap aplikasi dibuka.
List<Map<String, dynamic>> nilaiUntuk(
  List<MataKuliahModel> daftar, {
  required int geser,
}) {
  final hasil = <Map<String, dynamic>>[];
  var urut = 0;

  for (final matkul in daftar) {
    final benih = matkul.kode.hashCode.abs() % 11;
    final tugas = 76 + ((benih + geser * 2) % 15);
    final uts = 72 + ((benih * 3 + geser) % 17);
    final uas = 74 + ((benih * 5 + geser * 3) % 16);
    final akhir = double.parse(
      (tugas * 0.3 + uts * 0.3 + uas * 0.4).toStringAsFixed(1),
    );

    hasil.add({
      'id': ++urut,
      'mata_kuliah': matkul.nama,
      'kode': matkul.kode,
      'sks': matkul.sks,
      'uts': uts,
      'uas': uas,
      'tugas': tugas,
      'final_grade': akhir,
      'status': akhir >= 60 ? 'Lulus' : 'Belum Lulus',
    });
  }

  return hasil;
}

/// Ambil mata kuliah katalog berdasarkan kode, urut sesuai katalog.
List<MataKuliahModel> _matkul(List<String> kode) {
  return [
    for (final k in kode) katalogSemester5.firstWhere((m) => m.kode == k),
  ];
}

/// Akun bawaan aplikasi.
///
/// Akun pertama tetap memakai data demo yang lama (semua mata kuliah semester
/// 5, KRS kosong) supaya perilaku prototipe sebelumnya tidak berubah.
final List<AkunMahasiswa> daftarAkun = [
  AkunMahasiswa(
    profil: mahasiswaContoh,
    sandi: kSandiDemo,
    jadwal: katalogSemester5,
    krsAwal: const [],
    nilai: nilaiLokal(),
    presensi: presensiLokal(),
  ),
  _akunMahasiswa(
    id: 2,
    nim: '23181001',
    nama: 'Rizky Pratama',
    email: 'rizky.pratama@student.uin-malang.ac.id',
    prodi: 'Sistem Informasi',
    fakultas: 'Fakultas Ilmu Komputer',
    semester: 5,
    angkatan: '2023',
    sandi: 'rizky12345',
    kode: ['IF3201', 'IF3203', 'IF3205', 'IF3206', 'IF3210'],
    geser: 3,
  ),
  _akunMahasiswa(
    id: 3,
    nim: '23181002',
    nama: 'Nadia Rahmawati',
    email: 'nadia.rahmawati@student.uin-malang.ac.id',
    prodi: 'Teknik Informatika',
    fakultas: 'Fakultas Sains dan Teknologi',
    semester: 5,
    angkatan: '2023',
    sandi: 'nadia12345',
    kode: ['IF3202', 'IF3204', 'IF3207', 'IF3208', 'IF3211', 'IF3212'],
    geser: 6,
  ),
];

AkunMahasiswa _akunMahasiswa({
  required int id,
  required String nim,
  required String nama,
  required String email,
  required String prodi,
  required String fakultas,
  required int semester,
  required String angkatan,
  required String sandi,
  required List<String> kode,
  required int geser,
}) {
  final matkul = _matkul(kode);
  return AkunMahasiswa(
    profil: UserModel(
      id: id,
      nim: nim,
      nama: nama,
      email: email,
      prodi: prodi,
      fakultas: fakultas,
      semester: semester,
      angkatan: angkatan,
      fotoUrl: '',
    ),
    sandi: sandi,
    jadwal: matkul,
    krsAwal: matkul,
    nilai: nilaiUntuk(matkul, geser: geser),
    presensi: presensiDari(matkul, geser: geser),
  );
}

/// Cari akun berdasarkan NIM dan sandi; null bila tidak cocok.
AkunMahasiswa? cariAkun(String nim, String sandi) {
  for (final akun in daftarAkun) {
    if (akun.profil.nim == nim && akun.sandi == sandi) return akun;
  }
  return null;
}

/// Cari akun berdasarkan NIM saja (dipakai untuk menampilkan daftar akun).
AkunMahasiswa? akunDenganNim(String nim) {
  for (final akun in daftarAkun) {
    if (akun.profil.nim == nim) return akun;
  }
  return null;
}
