import 'package:material_ui/material_ui.dart';

import '../domain/kategori.dart';
import 'tokens.dart';

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
const _bln = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

String _pad2(int n) => n.toString().padLeft(2, '0');

/// "07.30"
String jam(DateTime t) => '${_pad2(t.hour)}.${_pad2(t.minute)}';

/// "Rabu, 9 Desember 2026"
String tanggalPanjang(DateTime t) => '${_hari[t.weekday - 1]}, ${t.day} ${_bulan[t.month - 1]} ${t.year}';

/// "Rabu, 9 Des 2026"
String tanggalHari(DateTime t) => '${_hari[t.weekday - 1]}, ${t.day} ${_bln[t.month - 1]} ${t.year}';

/// "9 Des 2026"
String tanggalPendek(DateTime t) => '${t.day} ${_bln[t.month - 1]} ${t.year}';

/// "10 Nov"
String tanggalBulan(DateTime t) => '${t.day} ${_bln[t.month - 1]}';

bool samaHari(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// "Hari ini, 07.30" / "Kemarin, 07.30" / "7 Des, 07.30"
String waktuRelatif(DateTime t, DateTime now) {
  if (samaHari(t, now)) return 'Hari ini, ${jam(t)}';
  if (samaHari(t, now.subtract(const Duration(days: 1)))) return 'Kemarin, ${jam(t)}';
  return '${tanggalBulan(t)}, ${jam(t)}';
}

/// "3 – 9 Des 2026" / "27 Nov – 3 Des 2026"
String rentang(DateTime a, DateTime b) {
  if (a.year != b.year) return '${tanggalPendek(a)} – ${tanggalPendek(b)}';
  if (a.month != b.month) return '${tanggalBulan(a)} – ${tanggalPendek(b)}';
  return '${a.day} – ${tanggalPendek(b)}';
}

/// Warna kategori: (teks, latar, titik)
typedef GayaKategori = ({Color fg, Color bg, Color dot});

GayaKategori gayaTensi(KategoriTensi k) => switch (k) {
      KategoriTensi.normal => (fg: K.catNormal, bg: K.catNormalBg, dot: K.dotNormal),
      KategoriTensi.meningkat => (fg: K.catMeningkat, bg: K.catMeningkatBg, dot: K.dotMeningkat),
      KategoriTensi.hipertensiTahap1 => (fg: K.catTahap1, bg: K.catTahap1Bg, dot: K.dotTahap1),
      KategoriTensi.hipertensiTahap2 => (fg: K.catTahap2, bg: K.catTahap2Bg, dot: K.dotTahap2),
    };

GayaKategori gayaGula(KategoriGula k) => switch (k) {
      KategoriGula.normal => (fg: K.catNormal, bg: K.catNormalBg, dot: K.dotNormal),
      KategoriGula.prediabetes => (fg: K.catMeningkat, bg: K.catMeningkatBg, dot: K.dotMeningkat),
      KategoriGula.tinggi => (fg: K.catTahap2, bg: K.catTahap2Bg, dot: K.dotTahap2),
    };

String deskripsiTensi(KategoriTensi k) => switch (k) {
      KategoriTensi.normal => 'Sistolik di bawah 120 dan diastolik di bawah 80.',
      KategoriTensi.meningkat => 'Sistolik 120–129 dan diastolik di bawah 80.',
      KategoriTensi.hipertensiTahap1 => 'Sistolik 130–139 atau diastolik 80–89.',
      KategoriTensi.hipertensiTahap2 => 'Sistolik 140 ke atas atau diastolik 90 ke atas.',
    };

String deskripsiGula(KategoriGula k) => switch (k) {
      KategoriGula.normal => 'Gula darah puasa di bawah 100 mg/dL.',
      KategoriGula.prediabetes => 'Gula darah puasa 100–125 mg/dL.',
      KategoriGula.tinggi => 'Gula darah puasa 126 mg/dL ke atas.',
    };
