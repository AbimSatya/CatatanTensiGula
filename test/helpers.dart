import 'dart:io';

import 'package:catatan_tensi_gula/app.dart';
import 'package:catatan_tensi_gula/data/repository.dart';
import 'package:catatan_tensi_gula/domain/models.dart';
import 'package:catatan_tensi_gula/state/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// "Sekarang" yang dipakai di tes & screenshot.
final jamContoh = DateTime(2026, 12, 9, 7, 35);

Profil profilContoh() => const Profil(nama: 'Nyoman', usia: 21, jenisKelamin: 'Laki-laki');

/// 16 catatan tensi (sama dengan data contoh desain v2), termasuk 4 contoh uji tugas.
List<TekananDarah> tensiContoh() {
  final awal = DateTime(2026, 11, 10, 7, 0);
  const idx = [0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22];
  const s = [126, 119, 131, 123, 128, 118, 134, 122, 129, 121, 125, 130];
  const d = [80, 76, 84, 78, 81, 75, 86, 77, 83, 79, 80, 84];
  return [
    for (var i = 0; i < idx.length; i++)
      TekananDarah(sistolik: s[i], diastolik: d[i], nadi: 74 + i % 6, waktu: awal.add(Duration(days: idx[i]))),
    TekananDarah(sistolik: 145, diastolik: 88, nadi: 84, waktu: DateTime(2026, 12, 6, 7, 45)),
    TekananDarah(sistolik: 128, diastolik: 85, nadi: 80, waktu: DateTime(2026, 12, 7, 8, 0)),
    TekananDarah(sistolik: 125, diastolik: 78, nadi: 76, waktu: DateTime(2026, 12, 8, 7, 15)),
    TekananDarah(sistolik: 118, diastolik: 76, nadi: 72, waktu: DateTime(2026, 12, 9, 7, 30)),
  ];
}

List<GulaDarah> gulaContoh() => [
      GulaDarah(nilai: 130, waktu: DateTime(2026, 12, 5, 6, 10)),
      GulaDarah(nilai: 96, waktu: DateTime(2026, 12, 7, 6, 20)),
      GulaDarah(nilai: 110, waktu: DateTime(2026, 12, 9, 6, 15)),
    ];

MemoryRepository repoContoh() => MemoryRepository(profil: profilContoh(), tensi: tensiContoh(), gula: gulaContoh());

bool _fontDimuat = false;

/// Memuat font asli (Plus Jakarta Sans) agar screenshot mirip HP.
Future<void> siapkanTes() async {
  if (_fontDimuat) return;
  _fontDimuat = true;
  final jakarta = FontLoader('PlusJakartaSans');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    jakarta.addFont(_bytes('assets/fonts/PlusJakartaSans-$w.ttf'));
  }
  await jakarta.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final f = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (f.existsSync()) await (FontLoader('MaterialIcons')..addFont(_bytes(f.path))).load();
  }
}

Future<ByteData> _bytes(String path) async => ByteData.sublistView(File(path).readAsBytesSync());

/// Layar HP 390x844 dp, skala 2, status bar 32 dp (sama dengan frame desain).
void aturLayar(WidgetTester tester) {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  tester.view.padding = const FakeViewPadding(top: 64);
  tester.view.viewPadding = const FakeViewPadding(top: 64);
  addTearDown(tester.view.reset);
}

Widget bungkusApp(CatatanRepository repo, {String lokasi = '/', bool statusTerang = false, bool tampilStatus = false}) {
  final app = ProviderScope(
    overrides: [
      repositoryProvider.overrideWithValue(repo),
      jamProvider.overrideWithValue(() => jamContoh),
    ],
    child: CatatanApp(initialLocation: lokasi),
  );
  if (!tampilStatus) return app;
  final c = statusTerang ? '#fff' : '#0F1B2D';
  final col = statusTerang ? Colors.white : const Color(0xFF0F1B2D);
  Widget svg(String s, double w, double h) => SvgPicture.string(s, width: w, height: h);
  return RepaintBoundary(
    key: const Key('layar'),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(children: [
        Positioned.fill(child: app),
        // Status bar & gesture bar tiruan (hanya untuk screenshot), sama seperti frame desain.
        Positioned(
          left: 22,
          right: 20,
          top: 0,
          height: 32,
          child: IgnorePointer(
            child: Row(children: [
              Text('22.05', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13, fontWeight: FontWeight.w600, color: col)),
              const Spacer(),
              svg('<svg viewBox="0 0 24 24" fill="$c"><path d="M2 22h20V2z"/></svg>', 15, 15),
              const SizedBox(width: 6),
              svg('<svg viewBox="0 0 24 24" fill="$c"><path d="M12 21 1.5 9.5A15.5 15.5 0 0 1 22.5 9.5z"/></svg>', 15, 15),
              const SizedBox(width: 6),
              svg('<svg viewBox="0 0 12 20"><rect x="4" y="0" width="4" height="2" rx="0.5" fill="$c"/><rect x="1" y="2" width="10" height="17" rx="2" fill="$c"/><rect x="2.5" y="6" width="7" height="11.5" rx="1" fill="#fff" opacity="0.35"/></svg>', 11, 16),
            ]),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 141,
          width: 108,
          height: 4,
          child: IgnorePointer(
            child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xCC1F2A3A), borderRadius: BorderRadius.circular(2))),
          ),
        ),
      ]),
    ),
  );
}

Future<void> tunggu(WidgetTester tester, [int kali = 10]) async {
  for (var i = 0; i < kali; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> isi(WidgetTester tester, String key, String teks) async {
  await tester.enterText(find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)), teks);
  await tester.pump();
}
