import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'tugas_model.dart';

/// Stateless: semua datanya berasal dari state bersama (TugasModel).
/// Dengan watch, halaman ini otomatis ikut berubah.
class HalamanStatistik extends StatelessWidget {
  const HalamanStatistik({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TugasModel>();
    final persen = model.persentase;
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Tugas')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _KartuAngka(label: 'Total', nilai: '${model.total}'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuAngka(
                      label: 'Selesai',
                      nilai: '${model.jumlahSelesai}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuAngka(
                      label: 'Aktif',
                      nilai: '${model.jumlahAktif}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Penyelesaian: ${persen.round()}%', style: teks.titleMedium),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: persen / 100,
                minHeight: 12,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuAngka extends StatelessWidget {
  const _KartuAngka({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(nilai, style: teks.headlineMedium),
            Text(label, style: teks.bodyMedium),
          ],
        ),
      ),
    );
  }
}