import 'package:flutter/foundation.dart';

import 'tugas_kuliah.dart';

/// State bersama (app state): dipakai halaman daftar, statistik, dan badge
/// navigasi. Tidak mengimpor pustaka UI, sehingga mudah diuji tanpa widget.
class TugasModel extends ChangeNotifier {
  final List<TugasKuliah> _daftar = []; // privat: ubah hanya lewat method
  int _idBerikut = 1;

  List<TugasKuliah> get daftar => List.unmodifiable(_daftar);
  int get total => _daftar.length;
  int get jumlahSelesai => _daftar.where((t) => t.selesai).length;
  int get jumlahAktif => total - jumlahSelesai;

  /// Persentase tugas selesai (0-100); 0 bila belum ada tugas.
  double get persentase => total == 0 ? 0 : jumlahSelesai / total * 100;

  void tambah({
    required String judul,
    required String mataKuliah,
    required DateTime tenggat,
  }) {
    if (judul.trim().isEmpty) {
      throw ArgumentError.value(judul, 'judul', 'tidak boleh kosong');
    }
    _daftar.add(
      TugasKuliah(
        id: _idBerikut++,
        judul: judul.trim(),
        mataKuliah: mataKuliah.trim(),
        tenggat: tenggat,
      ),
    );
    notifyListeners(); // beri tahu semua widget yang mendengarkan
  }

  /// Menandai tugas selesai (atau mengembalikannya ke aktif).
  void tandaiSelesai(int id, {bool selesai = true}) {
    final i = _daftar.indexWhere((t) => t.id == id);
    if (i == -1) return; // id tidak dikenal: abaikan
    _daftar[i] = _daftar[i].copyWith(selesai: selesai);
    notifyListeners();
  }

  void hapus(int id) {
    final sebelum = _daftar.length;
    _daftar.removeWhere((t) => t.id == id);
    if (_daftar.length != sebelum) notifyListeners();
  }
}