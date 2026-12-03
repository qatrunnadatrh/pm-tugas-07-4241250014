import 'package:flutter_test/flutter_test.dart';
import 'package:pm_tugas_07_4241250014/tugas_model.dart';

/// Model berisi dua tugas aktif (id 1 dan 2).
TugasModel _modelDuaTugas() {
  final model = TugasModel();
  model.tambah(
    judul: 'Laporan Praktikum',
    mataKuliah: 'Pemrograman Mobile',
    tenggat: DateTime(2026, 12, 20),
  );
  model.tambah(
    judul: 'Makalah',
    mataKuliah: 'Basis Data',
    tenggat: DateTime(2026, 12, 25),
  );
  return model;
}

void main() {
  test('tambah menambah tugas dan memberi tahu pendengar', () {
    final model = TugasModel();
    var notifikasi = 0;
    model.addListener(() => notifikasi++);

    model.tambah(
      judul: '  Laporan  ',
      mataKuliah: 'Pemrograman Mobile',
      tenggat: DateTime(2026, 12, 20),
    );

    expect(model.total, 1);
    expect(model.daftar.first.judul, 'Laporan'); // dipangkas spasinya
    expect(model.jumlahAktif, 1);
    expect(notifikasi, 1);
  });

  test('tandaiSelesai mengubah statistik', () {
    final model = _modelDuaTugas();

    model.tandaiSelesai(1);

    expect(model.jumlahSelesai, 1);
    expect(model.jumlahAktif, 1);
    expect(model.persentase, 50.0);
  });

  test('tandaiSelesai(selesai: false) mengembalikan tugas menjadi aktif', () {
    final model = _modelDuaTugas();
    model.tandaiSelesai(1);

    model.tandaiSelesai(1, selesai: false);

    expect(model.jumlahSelesai, 0);
    expect(model.jumlahAktif, 2);
  });

  test('hapus menghapus tugas; id tidak dikenal tidak mengubah apa pun', () {
    final model = _modelDuaTugas();
    var notifikasi = 0;
    model.addListener(() => notifikasi++);

    model.hapus(1);
    expect(model.total, 1);
    expect(notifikasi, 1);

    model.hapus(99); // tidak ada
    expect(model.total, 1);
    expect(notifikasi, 1); // tidak ada notifikasi tambahan
  });

  test('persentase 0 saat belum ada tugas', () {
    expect(TugasModel().persentase, 0);
  });

  test('judul kosong ditolak', () {
    final model = TugasModel();
    expect(
      () => model.tambah(
        judul: '   ',
        mataKuliah: 'Basis Data',
        tenggat: DateTime(2026, 12, 20),
      ),
      throwsArgumentError,
    );
    expect(model.total, 0);
  });
}