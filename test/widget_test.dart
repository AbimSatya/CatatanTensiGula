import 'package:catatan_tensi_gula/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(siapkanTes);

  testWidgets('Beranda menampilkan catatan terakhir dan rata-rata 7 hari', (tester) async {
    aturLayar(tester);
    await tester.pumpWidget(bungkusApp(repoContoh()));
    await tunggu(tester);
    expect(find.text('Halo, Nyoman'), findsOneWidget);
    expect(find.text('Rabu, 9 Desember 2026'), findsOneWidget);
    expect(find.text('118/76'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('110'), findsOneWidget);
    expect(find.text('Prediabetes'), findsOneWidget);
    expect(find.text('129/82'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
    expect(find.text('3 – 9 Des 2026'), findsOneWidget);
    expect(find.text('Nadi 72 bpm'), findsOneWidget);
    expect(find.text('Hari ini, 07.30'), findsOneWidget);
  });

  testWidgets('Catat tekanan darah valid → kategori Meningkat → tersimpan', (tester) async {
    aturLayar(tester);
    final repo = MemoryRepository();
    await tester.pumpWidget(bungkusApp(repo));
    await tunggu(tester);
    await tester.tap(find.byKey(const Key('aksi-catat-tensi')));
    await tunggu(tester);
    expect(find.text('Catat Tekanan Darah'), findsOneWidget);
    await isi(tester, 'input-sistolik', '125');
    await isi(tester, 'input-diastolik', '78');
    await isi(tester, 'input-nadi', '76');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(find.descendant(of: find.byKey(const Key('preview-kategori')), matching: find.text('Meningkat')), findsWidgets);
    await tester.tap(find.byKey(const Key('tombol-simpan')));
    await tunggu(tester);
    final data = await repo.getTensi();
    expect(data.single.sistolik, 125);
    expect(data.single.diastolik, 78);
    expect(data.single.nadi, 76);
    expect(find.text('125/78'), findsWidgets); // kembali ke Beranda
  });

  testWidgets('Validasi 120/130 menampilkan error dan Simpan nonaktif', (tester) async {
    aturLayar(tester);
    final repo = MemoryRepository();
    await tester.pumpWidget(bungkusApp(repo, lokasi: '/catat-tensi'));
    await tunggu(tester);
    await isi(tester, 'input-sistolik', '120');
    await isi(tester, 'input-diastolik', '130');
    await isi(tester, 'input-nadi', '76');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(find.text('Tidak valid: sistolik harus lebih besar dari diastolik.'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('preview-kategori')), matching: find.text('—')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tombol-simpan')));
    await tunggu(tester);
    expect(await repo.getTensi(), isEmpty);
  });

  testWidgets('Validasi rentang sistolik/diastolik', (tester) async {
    aturLayar(tester);
    await tester.pumpWidget(bungkusApp(MemoryRepository(), lokasi: '/catat-tensi'));
    await tunggu(tester);
    await isi(tester, 'input-sistolik', '260');
    await isi(tester, 'input-diastolik', '30');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(find.text('Sistolik harus 70–250 mmHg.'), findsOneWidget);
    expect(find.text('Diastolik harus 40–150 mmHg.'), findsOneWidget);
  });

  testWidgets('Catat gula darah puasa 110 → Prediabetes', (tester) async {
    aturLayar(tester);
    final repo = MemoryRepository();
    await tester.pumpWidget(bungkusApp(repo));
    await tunggu(tester);
    await tester.tap(find.byKey(const Key('aksi-catat-gula')));
    await tunggu(tester);
    await isi(tester, 'input-gula', '110');
    expect(find.byKey(const Key('preview-judul')), findsOneWidget);
    expect((tester.widget<Text>(find.byKey(const Key('preview-judul')))).data, 'Prediabetes');
    await tester.tap(find.byKey(const Key('tombol-simpan')));
    await tunggu(tester);
    expect((await repo.getGula()).single.nilai, 110);
  });

  testWidgets('Riwayat: filter Tekanan Darah / Gula Darah', (tester) async {
    aturLayar(tester);
    await tester.pumpWidget(bungkusApp(repoContoh(), lokasi: '/riwayat'));
    await tunggu(tester);
    expect(find.text('Hari ini · Rabu, 9 Des 2026'), findsOneWidget);
    expect(find.text('118/76'), findsOneWidget);
    expect(find.text('Gula darah puasa · 06.15'), findsOneWidget);
    await tester.tap(find.byKey(const Key('filter-tensi')));
    await tunggu(tester, 3);
    expect(find.text('Gula darah puasa · 06.15'), findsNothing);
    expect(find.text('118/76'), findsOneWidget);
    await tester.tap(find.byKey(const Key('filter-gula')));
    await tunggu(tester, 3);
    expect(find.text('118/76'), findsNothing);
    expect(find.text('Gula darah puasa · 06.15'), findsOneWidget);
  });

  testWidgets('Riwayat kosong menampilkan pesan', (tester) async {
    aturLayar(tester);
    await tester.pumpWidget(bungkusApp(MemoryRepository(), lokasi: '/riwayat'));
    await tunggu(tester);
    expect(find.text('Belum ada catatan'), findsOneWidget);
  });

  testWidgets('Grafik menampilkan ringkasan 30 hari', (tester) async {
    aturLayar(tester);
    await tester.pumpWidget(bungkusApp(repoContoh(), lokasi: '/grafik'));
    await tunggu(tester);
    expect(find.text('10 Nov – 9 Des 2026'), findsOneWidget);
    expect(find.text('Berdasarkan 16 catatan tekanan darah.'), findsOneWidget);
  });

  testWidgets('Profil: ubah dan simpan', (tester) async {
    aturLayar(tester);
    final repo = MemoryRepository();
    await tester.pumpWidget(bungkusApp(repo, lokasi: '/profil'));
    await tunggu(tester);
    await tester.enterText(find.descendant(of: find.byKey(const Key('input-nama')), matching: find.byType(TextField)), 'Nyoman');
    await isi(tester, 'input-usia', '21');
    await tester.tap(find.byKey(const Key('input-jenis-kelamin')));
    await tunggu(tester, 5);
    await tester.tap(find.byKey(const Key('pilih-laki-laki')));
    await tunggu(tester, 5);
    await tester.tap(find.byKey(const Key('tombol-simpan-profil')));
    await tunggu(tester);
    final p = await repo.getProfil();
    expect(p!.nama, 'Nyoman');
    expect(p.usia, 21);
    expect(p.jenisKelamin, 'Laki-laki');
    expect(find.text('Profil disimpan'), findsOneWidget);
  });

  testWidgets('Bottom nav berpindah tab', (tester) async {
    aturLayar(tester);
    await tester.pumpWidget(bungkusApp(repoContoh()));
    await tunggu(tester);
    await tester.tap(find.byKey(const Key('nav-riwayat')));
    await tunggu(tester, 3);
    expect(find.text('Riwayat'), findsWidgets);
    await tester.tap(find.byKey(const Key('nav-grafik')));
    await tunggu(tester, 3);
    expect(find.text('Grafik Tekanan Darah'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-profil')));
    await tunggu(tester, 3);
    expect(find.text('Profil Pengguna'), findsOneWidget);
  });
}
