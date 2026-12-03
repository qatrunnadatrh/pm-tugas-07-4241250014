import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'tugas_kuliah.dart';
import 'tugas_model.dart';

/// Stateful karena memegang resource (controller) dan ephemeral state
/// (tanggal tenggat) yang hanya dipakai form ini.
class HalamanForm extends StatefulWidget {
  const HalamanForm({super.key});

  @override
  State<HalamanForm> createState() => _HalamanFormState();
}

class _HalamanFormState extends State<HalamanForm> {
  late final TextEditingController _judul;
  late final TextEditingController _mataKuliah;
  final _kunci = GlobalKey<FormState>();
  late DateTime _tenggat;

  @override
  void initState() {
    super.initState();
    // Dibuat sekali di initState, bukan di build (agar teks tidak hilang).
    _judul = TextEditingController();
    _mataKuliah = TextEditingController();
    final sekarang = DateTime.now();
    _tenggat = DateTime(sekarang.year, sekarang.month, sekarang.day)
        .add(const Duration(days: 7));
  }

  @override
  void dispose() {
    // Controller memegang resource: wajib dibuang saat halaman ditutup.
    _judul.dispose();
    _mataKuliah.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tenggat,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    // Setelah await, halaman mungkin sudah ditutup.
    if (!mounted) return;
    if (hasil != null) setState(() => _tenggat = hasil);
  }

  void _simpan() {
    if (!(_kunci.currentState?.validate() ?? false)) return;

    context.read<TugasModel>().tambah(
          judul: _judul.text,
          mataKuliah: _mataKuliah.text,
          tenggat: _tenggat,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tugas ditambahkan')),
    );
    context.pop(); // kembali ke daftar
  }

  String? _wajibIsi(String? nilai, String nama) =>
      (nilai == null || nilai.trim().isEmpty) ? '$nama tidak boleh kosong' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Tugas')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _kunci,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _judul,
                    decoration: const InputDecoration(
                      labelText: 'Judul tugas',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _wajibIsi(v, 'Judul'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _mataKuliah,
                    decoration: const InputDecoration(
                      labelText: 'Mata kuliah',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _wajibIsi(v, 'Mata kuliah'),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _pilihTanggal,
                    icon: const Icon(Icons.event),
                    label: Text('Tenggat: ${_tenggat.tanggalPendek}'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _simpan,
                    child: const Text('Simpan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}