import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'tokens.dart';

/// Kerangka 4 tab dengan bottom nav modern (.bottomnav).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  static const tabs = [
    (path: '/', label: 'Beranda', icon: Ic.home),
    (path: '/riwayat', label: 'Riwayat', icon: Ic.history),
    (path: '/grafik', label: 'Grafik', icon: Ic.chart),
    (path: '/profil', label: 'Profil', icon: Ic.person),
  ];

  @override
  Widget build(BuildContext context) {
    final aktif = tabs.indexWhere((t) => t.path == location).clamp(0, 3);
    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: _NavBar(aktif: aktif, onTap: (i) => context.go(tabs[i].path)),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.aktif, required this.onTap});
  final int aktif;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      height: 66 + math.max(inset, 14),
      padding: EdgeInsets.fromLTRB(6, 8, 6, math.max(inset, 14)),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [BoxShadow(color: Color(0x0F0F1B2D), offset: Offset(0, -6), blurRadius: 22)],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < AppShell.tabs.length; i++)
          Expanded(child: _NavItem(tab: AppShell.tabs[i], aktif: i == aktif, onTap: () => onTap(i))),
      ]),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.aktif, required this.onTap});
  final ({String path, String label, Ic icon}) tab;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: aktif,
        label: tab.label,
        excludeSemantics: true,
        child: GestureDetector(
          key: Key('nav-${tab.label.toLowerCase()}'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 62,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: aktif
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFD9F2F0), Color(0xFFDCE8FD)],
                      )
                    : null,
              ),
              alignment: Alignment.center,
              child: AppIcon(tab.icon, size: 22, color: aktif ? K.primaryDark : K.text3),
            ),
            const SizedBox(height: 4),
            Text(tab.label, style: ts(11.5, aktif ? w800 : w600, color: aktif ? K.primaryDark : K.text3)),
          ]),
        ),
      );
}
