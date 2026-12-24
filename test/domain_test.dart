import 'package:catatan_tensi_gula/domain/kategori.dart';
import 'package:catatan_tensi_gula/domain/models.dart';
import 'package:catatan_tensi_gula/domain/statistik.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Contoh uji tugas', () {
    test('118/76 normal', () => expect(kategoriTensi(118, 76), KategoriTensi.normal));
    test('125/78 meningkat', () => expect(kategoriTensi(125, 78), KategoriTensi.meningkat));
    test('128/85 hipertensi tahap 1', () => expect(kategoriTensi(128, 85), KategoriTensi.hipertensiTahap1));
    test('145/88 hipertensi tahap 2', () => expect(kategoriTensi(145, 88), KategoriTensi.hipertensiTahap2));
    test('120/130 tidak valid', () {
      final v = validasiTensi(120, 130);
      expect(v.valid, isFalse);
      expect(v.umum, pesanSistolikLebihBesar);
    });
    test('gula 110 prediabetes', () => expect(kategoriGula(110), KategoriGula.prediabetes));
  });

  group('Batas kategori tekanan darah', () {
    final kasus = <(int, int, KategoriTensi)>[
      (119, 79, KategoriTensi.normal),
      (120, 79, KategoriTensi.meningkat),
      (129, 79, KategoriTensi.meningkat),
      (130, 79, KategoriTensi.hipertensiTahap1),
      (139, 89, KategoriTensi.hipertensiTahap1),
      (140, 70, KategoriTensi.hipertensiTahap2),
      (100, 90, KategoriTensi.hipertensiTahap2),
      (125, 80, KategoriTensi.hipertensiTahap1), // meningkat vs tahap 1 -> tahap 1
      (110, 85, KategoriTensi.hipertensiTahap1),
      (135, 95, KategoriTensi.hipertensiTahap2),
    ];
    for (final (s, d, k) in kasus) {
      test('$s/$d -> ${k.label}', () => expect(kategoriTensi(s, d), k));
    }
  });

  group('Batas kategori gula darah puasa', () {
    test('99 normal', () => expect(kategoriGula(99), KategoriGula.normal));
    test('100 prediabetes', () => expect(kategoriGula(100), KategoriGula.prediabetes));
    test('125 prediabetes', () => expect(kategoriGula(125), KategoriGula.prediabetes));
    test('126 tinggi', () => expect(kategoriGula(126), KategoriGula.tinggi));
  });

  group('Validasi tekanan darah', () {
    test('sistolik 69 tidak valid', () => expect(validasiTensi(69, 50).sistolik, pesanSistolikRentang));
    test('sistolik 70 valid', () => expect(validasiTensi(70, 50).valid, isTrue));
    test('sistolik 250 valid', () => expect(validasiTensi(250, 100).valid, isTrue));
    test('sistolik 251 tidak valid', () => expect(validasiTensi(251, 100).sistolik, pesanSistolikRentang));
    test('diastolik 39 tidak valid', () => expect(validasiTensi(120, 39).diastolik, pesanDiastolikRentang));
    test('diastolik 40 valid', () => expect(validasiTensi(120, 40).valid, isTrue));
    test('diastolik 150 valid', () => expect(validasiTensi(160, 150).valid, isTrue));
    test('diastolik 151 tidak valid', () => expect(validasiTensi(200, 151).diastolik, pesanDiastolikRentang));
    test('sistolik sama dengan diastolik tidak valid', () => expect(validasiTensi(100, 100).umum, pesanSistolikLebihBesar));
    test('118/76 valid', () => expect(validasiTensi(118, 76).valid, isTrue));
  });

  group('Validasi angka positif (nadi & gula)', () {
    test('kosong', () => expect(validasiAngkaPositif('', nama: 'Nadi'), isNotNull));
    test('bukan angka', () => expect(validasiAngkaPositif('abc', nama: 'Nadi'), isNotNull));
    test('nol', () => expect(validasiAngkaPositif('0', nama: 'Gula darah'), isNotNull));
    test('positif valid', () => expect(validasiAngkaPositif('72', nama: 'Nadi'), isNull));
  });

  group('Rata-rata 7 hari', () {
    final sekarang = DateTime(2026, 12, 9, 22, 5);
    final tensi = [
      TekananDarah(sistolik: 118, diastolik: 76, nadi: 72, waktu: DateTime(2026, 12, 9, 7, 30)),
      TekananDarah(sistolik: 125, diastolik: 78, nadi: 76, waktu: DateTime(2026, 12, 8, 7, 15)),
      TekananDarah(sistolik: 128, diastolik: 85, nadi: 80, waktu: DateTime(2026, 12, 7, 8, 0)),
      TekananDarah(sistolik: 145, diastolik: 88, nadi: 84, waktu: DateTime(2026, 12, 3, 0, 0)), // batas awal 7 hari
      TekananDarah(sistolik: 200, diastolik: 120, nadi: 99, waktu: DateTime(2026, 12, 2, 23, 59)), // di luar jendela
    ];
    final gula = [
      GulaDarah(nilai: 110, waktu: DateTime(2026, 12, 9, 6, 15)),
      GulaDarah(nilai: 96, waktu: DateTime(2026, 12, 7, 6, 20)),
      GulaDarah(nilai: 130, waktu: DateTime(2026, 12, 5, 6, 10)),
      GulaDarah(nilai: 300, waktu: DateTime(2026, 11, 30, 6, 0)), // di luar jendela
    ];

    test('rata-rata tensi 129/82 dari 4 catatan', () {
      final r = rataTensi7Hari(tensi, sekarang)!;
      expect(r.jumlah, 4);
      expect(r.sistolik, 129); // (118+125+128+145)/4 = 129
      expect(r.diastolik, 82); // 81,75 -> 82
      expect(r.nadi, 78);
    });
    test('rata-rata gula 112 dari 3 catatan', () {
      final r = rataGula7Hari(gula, sekarang)!;
      expect(r.jumlah, 3);
      expect(r.nilai, 112);
    });
    test('data kosong -> null', () {
      expect(rataTensi7Hari([], sekarang), isNull);
      expect(rataGula7Hari([], sekarang), isNull);
    });
    test('tensi 30 hari diurutkan dari terlama', () {
      final d = tensi30Hari(tensi, sekarang);
      expect(d.length, 5);
      expect(d.first.sistolik, 200);
      expect(d.last.sistolik, 118);
    });
  });
}
