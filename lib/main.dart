import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'halaman_daftar.dart';
import 'halaman_form.dart';
import 'halaman_statistik.dart';
import 'tugas_model.dart';

void main() => runApp(
      ChangeNotifierProvider(
        create: (_) => TugasModel(), // satu objek untuk seluruh aplikasi
        child: PlannerApp(router: buatRouter()),
      ),
    );

GoRouter buatRouter() {
  final kunciRoot = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: kunciRoot,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => KerangkaNavigasi(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HalamanDaftar(),
                routes: [
                  GoRoute(
                    path: 'tambah', // URL lengkap: /tambah
                    parentNavigatorKey: kunciRoot, // layar penuh, tanpa bar
                    builder: (context, state) => const HalamanForm(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/statistik',
                builder: (context, state) => const HalamanStatistik(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class PlannerApp extends StatelessWidget {
  const PlannerApp({super.key, required this.router});

  final GoRouter router;

  static const Color _seed = Color(0xFF3949AB);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Planner Tugas Kuliah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      routerConfig: router,
    );
  }
}

/// Kerangka navigasi dengan badge jumlah tugas aktif.
class KerangkaNavigasi extends StatelessWidget {
  const KerangkaNavigasi({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    // select: widget ini dibangun ulang HANYA bila jumlahAktif berubah.
    final aktif = context.select((TugasModel m) => m.jumlahAktif);

    Widget dengan(IconData ikon) => Badge.count(
          count: aktif,
          isLabelVisible: aktif > 0,
          child: Icon(ikon),
        );

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: dengan(Icons.checklist_outlined),
            selectedIcon: dengan(Icons.checklist),
            label: 'Tugas',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
        ],
      ),
    );
  }
}