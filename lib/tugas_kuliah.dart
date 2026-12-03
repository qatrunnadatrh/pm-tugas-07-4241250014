/// Satu tugas kuliah. Immutable: perubahan dilakukan lewat copyWith.
class TugasKuliah {
  const TugasKuliah({
    required this.id,
    required this.judul,
    required this.mataKuliah,
    required this.tenggat,
    this.selesai = false,
  });

  final int id;
  final String judul;
  final String mataKuliah;
  final DateTime tenggat;
  final bool selesai;

  TugasKuliah copyWith({bool? selesai}) => TugasKuliah(
        id: id,
        judul: judul,
        mataKuliah: mataKuliah,
        tenggat: tenggat,
        selesai: selesai ?? this.selesai,
      );

  /// True bila belum selesai dan tenggatnya sudah lewat (dibanding hari ini).
  bool get terlambat {
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    return !selesai && tenggat.isBefore(hariIni);
  }
}

extension TanggalPendek on DateTime {
  /// Contoh: 05/12/2026
  String get tanggalPendek =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
}