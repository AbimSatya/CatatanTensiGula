// Membuat screenshot tiap layar (golden) dengan data contoh.
// Jalankan: SCREENSHOT=1 flutter test test/screenshot_test.dart --update-goldens
// Tanpa SCREENSHOT=1 tes ini dilewati agar flutter test tetap lulus di semua OS.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:catatan_tensi_gula/data/repository.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

final _aktif = Platform.environment['SCREENSHOT'] == '1';

Future<void> _foto(WidgetTester tester, String id) async {
  await tunggu(tester, 12);
  final ro = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('layar')));
  await tester.runAsync(() async {
    final img = await ro.toImage(pixelRatio: 2);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    File('../screens-app/$id.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
  debugDisableShadows = true;
}

/// Ukuran layar HP + bayangan asli (flutter_test default-nya menggambar bayangan kotak padat).
void _layar(WidgetTester tester) {
  aturLayar(tester);
  debugDisableShadows = false;
}

void main() {
  setUpAll(siapkanTes);

  Future<void> buka(WidgetTester tester, String lokasi, {bool terang = false}) async {
    _layar(tester);
    await tester.pumpWidget(bungkusApp(repoContoh(), lokasi: lokasi, tampilStatus: true, statusTerang: terang));
    await tunggu(tester, 3);
  }

  testWidgets('beranda', skip: !_aktif, (tester) async {
    await buka(tester, '/', terang: true);
    await _foto(tester, 'beranda');
  });

  testWidgets('catat-tensi', skip: !_aktif, (tester) async {
    await buka(tester, '/catat-tensi');
    await isi(tester, 'input-sistolik', '125');
    await isi(tester, 'input-diastolik', '78');
    await isi(tester, 'input-nadi', '76');
    FocusManager.instance.primaryFocus?.unfocus();
    await _foto(tester, 'catat-tensi');
  });

  testWidgets('catat-tensi-error', skip: !_aktif, (tester) async {
    await buka(tester, '/catat-tensi');
    await isi(tester, 'input-sistolik', '120');
    await isi(tester, 'input-diastolik', '130');
    await isi(tester, 'input-nadi', '76');
    FocusManager.instance.primaryFocus?.unfocus();
    await _foto(tester, 'catat-tensi-error');
  });

  testWidgets('catat-gula', skip: !_aktif, (tester) async {
    await buka(tester, '/catat-gula');
    await isi(tester, 'input-gula', '110');
    await _foto(tester, 'catat-gula');
  });

  testWidgets('riwayat', skip: !_aktif, (tester) async {
    await buka(tester, '/riwayat');
    await _foto(tester, 'riwayat');
  });

  testWidgets('grafik', skip: !_aktif, (tester) async {
    await buka(tester, '/grafik');
    await _foto(tester, 'grafik');
  });

  testWidgets('profil', skip: !_aktif, (tester) async {
    await buka(tester, '/profil', terang: true);
    await _foto(tester, 'profil');
  });

  testWidgets('beranda-kosong', skip: !_aktif, (tester) async {
    _layar(tester);
    await tester.pumpWidget(bungkusApp(MemoryRepository(), tampilStatus: true, statusTerang: true));
    await _foto(tester, 'beranda-kosong');
  });

  testWidgets('riwayat-kosong', skip: !_aktif, (tester) async {
    _layar(tester);
    await tester.pumpWidget(bungkusApp(MemoryRepository(), lokasi: '/riwayat', tampilStatus: true));
    await _foto(tester, 'riwayat-kosong');
  });

  testWidgets('grafik-kosong', skip: !_aktif, (tester) async {
    _layar(tester);
    await tester.pumpWidget(bungkusApp(MemoryRepository(), lokasi: '/grafik', tampilStatus: true));
    await _foto(tester, 'grafik-kosong');
  });
}
