import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/screens/beranda_screen.dart';
import 'ui/screens/catat_gula_screen.dart';
import 'ui/screens/catat_tensi_screen.dart';
import 'ui/screens/grafik_screen.dart';
import 'ui/screens/profil_screen.dart';
import 'ui/screens/riwayat_screen.dart';
import 'ui/shell.dart';
import 'ui/tokens.dart';

GoRouter buatRouter({String initialLocation = '/'}) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        ShellRoute(
          builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
          routes: [
            GoRoute(path: '/', pageBuilder: (c, s) => const NoTransitionPage(child: BerandaScreen())),
            GoRoute(path: '/riwayat', pageBuilder: (c, s) => const NoTransitionPage(child: RiwayatScreen())),
            GoRoute(path: '/grafik', pageBuilder: (c, s) => const NoTransitionPage(child: GrafikScreen())),
            GoRoute(path: '/profil', pageBuilder: (c, s) => const NoTransitionPage(child: ProfilScreen())),
          ],
        ),
        GoRoute(path: '/catat-tensi', builder: (c, s) => const CatatTensiScreen()),
        GoRoute(path: '/catat-gula', builder: (c, s) => const CatatGulaScreen()),
      ],
    );

class CatatanApp extends ConsumerStatefulWidget {
  const CatatanApp({super.key, this.initialLocation = '/'});
  final String initialLocation;

  @override
  ConsumerState<CatatanApp> createState() => _CatatanAppState();
}

class _CatatanAppState extends ConsumerState<CatatanApp> {
  late final GoRouter _router = buatRouter(initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Catatan Tensi & Gula',
        debugShowCheckedModeBanner: false,
        theme: buatTema(),
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: _router,
      );
}
