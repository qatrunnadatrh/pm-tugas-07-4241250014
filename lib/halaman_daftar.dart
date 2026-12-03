import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'tugas_kuliah.dart';
import 'tugas_model.dart';

enum FilterTugas {
  semua('Semua'),
  aktif('Aktif'),
  selesai('Selesai');

  const FilterTugas(this.label);

  final String label;
}

/// Stateful karena memegang ephemeral state: filter yang sedang dipilih.
/// Filter hanya dipakai halaman ini, jadi cukup dikelola dengan setState.
class HalamanDaftar extends StatefulWidget {
  const HalamanDaftar({super.key});

  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

class _HalamanDaftarState extends State<HalamanDaftar> {
  FilterTugas _filter = FilterTugas.semua; // state lokal

  @override
  Widget build(BuildContext context) {
    // watch: daftar dibangun ulang saat state bersama berubah
    final semua = context.watch<TugasModel>().daftar;
    final tampil = switch (_filter) {
      FilterTugas.semua => semua,
      FilterTugas.aktif => semua.where((t) => !t.selesai).toList(),
      FilterTugas.selesai => semua.where((t) => t.selesai).toList(),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Planner Tugas Kuliah')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  for (final f in FilterTugas.values)
                    FilterChip(
                      label: Text(f.label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: tampil.isEmpty
                ? Center(
                    child: Text(
                      semua.isEmpty
                          ? 'Belum ada tugas. Tekan Tambah untuk membuat.'
                          : 'Tidak ada tugas pada filter ini.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
                    itemCount: tampil.length,
                    itemBuilder: (context, i) => KartuTugas(tugas: tampil[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tambah'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}

class KartuTugas extends StatelessWidget {
  const KartuTugas({super.key, required this.tugas});

  final TugasKuliah tugas;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final terlambat = tugas.terlambat;

    return Card(
      child: ListTile(
        leading: Checkbox(
          value: tugas.selesai,
          // read: di dalam callback tidak perlu mendengarkan perubahan
          onChanged: (nilai) => context
              .read<TugasModel>()
              .tandaiSelesai(tugas.id, selesai: nilai ?? false),
        ),
        title: Text(
          tugas.judul,
          style: tugas.selesai
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text(
          '${tugas.mataKuliah} · ${tugas.tenggat.tanggalPendek}'
          '${terlambat ? ' · terlambat' : ''}',
          style: terlambat ? TextStyle(color: skema.error) : null,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Hapus',
          onPressed: () => context.read<TugasModel>().hapus(tugas.id),
        ),
      ),
    );
  }
}