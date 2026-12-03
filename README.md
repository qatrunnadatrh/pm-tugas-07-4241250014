# pm-tugas-07-4241250014
Tugas Rutin 7: Planner Tugas Kuliah dengan State Management (Flutter + Provider) oleh Qatrunnada Athirah Herdiyanto (4241250014), kelas PSIK 24C.

Aplikasi pencatat tugas kuliah dengan tiga halaman yang berbagi state: daftar tugas, form tambah tugas, dan statistik.

## Cara menjalankan
```bash
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
```

## Tangkapan layar
| Daftar tugas | Form tambah | Statistik |
|--------------|-------------|-----------|
| ![daftar](screenshot/daftar.png) | ![form](screenshot/form.png) | ![statistik](screenshot/statistik.png) |

## Letak state
```mermaid
graph TD
    A["ChangeNotifierProvider: TugasModel (STATE BERSAMA)"] --> B["PlannerApp"]
    B --> C["KerangkaNavigasi: context.select jumlahAktif -> badge"]
    C --> D["HalamanDaftar [Stateful]: _filter (LOKAL, setState)"]
    C --> E["HalamanStatistik [Stateless]: context.watch TugasModel"]
    B --> F["HalamanForm [Stateful]: controller + _tenggat (LOKAL)"]
    D -. "context.read: tandaiSelesai, hapus" .-> A
    F -. "context.read: tambah" .-> A
```

| State | Letak | Alasan |
|-------|-------|--------|
| Daftar tugas (judul, mata kuliah, tenggat, selesai) | `TugasModel` (Provider), bersama | Dipakai tiga tempat sekaligus: daftar, statistik, dan badge navigasi. |
| Filter Semua/Aktif/Selesai | `_HalamanDaftarState`, lokal (`setState`) | Ephemeral state: hanya dipakai halaman daftar dan tidak perlu diketahui halaman lain. |
| `TextEditingController` dan tanggal tenggat | `_HalamanFormState`, lokal | Hanya hidup selama form terbuka; dibuat di `initState`, dibuang di `dispose`. |
| Jumlah tugas aktif untuk badge | turunan dari `TugasModel` lewat `context.select` | Badge hanya dibangun ulang bila angkanya berubah. |

## Penjelasan lifecycle dan pilihan Provider
Lifecycle yang saya pakai ada di HalamanForm. TextEditingController untuk judul dan mata kuliah saya buat di initState, bukan di build, supaya objeknya hanya dibuat sekali dan teks yang diketik tidak hilang saat widget dibangun ulang. Controller itu memegang resource, jadi saya buang di dispose agar tidak terjadi kebocoran memori ketika halaman ditutup. Setelah await showDatePicker saya memeriksa mounted sebelum memanggil setState, karena halaman bisa saja sudah ditutup saat dialog menunggu. Di HalamanDaftar, filter Semua/Aktif/Selesai saya simpan dengan setState karena itu ephemeral state: hanya dipakai satu halaman dan tidak perlu diketahui halaman lain.

Data tugas dipakai tiga tempat sekaligus: daftar, statistik, dan badge di navigasi, sehingga saya menaruhnya di TugasModel yang menjadi state bersama. Saya memilih Provider dengan ChangeNotifier dibanding Cubit karena aplikasinya kecil dan alurnya sederhana, boilerplate-nya lebih sedikit, dan modelnya tetap mudah diuji dengan unit test tanpa UI. Badge memakai context.select supaya hanya dibangun ulang bila jumlah tugas aktif berubah, sedangkan tombol di dalam onPressed memakai context.read karena tidak perlu mendengarkan perubahan. Bila aplikasi tumbuh dan logikanya makin kompleks, saya akan mempertimbangkan Cubit.

## Pemenuhan spesifikasi
1. **Model dan state bersama:** `TugasKuliah` dan `TugasModel` (ChangeNotifier) dengan `tambah`, `tandaiSelesai`, dan `hapus`.
2. **Daftar + FilterChip:** Semua/Aktif/Selesai dikelola `setState` di `HalamanDaftar`.
3. **Form:** controller dibuat di `initState`, dibuang di `dispose`; tombol Simpan menambah tugas ke state bersama lalu kembali (`context.pop()`).
4. **Statistik dan badge:** jumlah total, selesai, persentase; badge tugas aktif di navigasi memakai `context.select`.
5. **Navigasi:** go_router dengan `StatefulShellRoute`; form di rute `/tambah`.
6. **Unit test:** 6 test logika `TugasModel` di `test/tugas_model_test.dart` (tanpa UI).

## Kendala & Solusi
1. **Kendala:** Saat memeriksa isi folder `test` dengan `dir test`, file `tugas_model_test.dart` ternyata berukuran 0 byte. Kode test belum tertempel atau belum tersimpan, jadi `flutter test` tidak akan menemukan test apa pun.
   **Solusi:** Saya menempelkan kode test ke file itu, menyimpannya dengan Ctrl+S, lalu mengecek ukurannya lagi dengan `dir test` sebelum menjalankan `flutter test`.
2. **Kendala:** Saya sempat salah mengetik perintah `dir` menjadi `dip`, sehingga muncul pesan `'dip' is not recognized as an internal or external command`.
   **Solusi:** Saya menyadari itu salah ketik, lalu mengulang dengan perintah yang benar, yaitu `dir test`.
3. **Kendala:** Proyek hasil `flutter create` membawa `test/widget_test.dart` untuk aplikasi counter bawaan. File itu akan gagal begitu `main.dart` diganti dengan aplikasi planner.
   **Solusi:** Saya menghapus file bawaan tersebut dan menggantinya dengan unit test `TugasModel` di `test/tugas_model_test.dart`.

## Pernyataan Penggunaan AI
Saya menggunakan AI untuk membantu menyusun kode. Saya sudah menjalankan, menguji, dan memahami kode serta penjelasan tersebut.