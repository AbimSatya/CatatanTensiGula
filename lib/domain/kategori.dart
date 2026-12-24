/// Logika bisnis murni (tanpa Flutter) agar mudah dites.
library;

/// Kategori tekanan darah, berurutan dari paling rendah ke paling tinggi.
enum KategoriTensi {
  normal('Normal'),
  meningkat('Meningkat'),
  hipertensiTahap1('Hipertensi tahap 1'),
  hipertensiTahap2('Hipertensi tahap 2');

  const KategoriTensi(this.label);
  final String label;
}

/// Kategori gula darah puasa.
enum KategoriGula {
  normal('Normal'),
  prediabetes('Prediabetes'),
  tinggi('Tinggi');

  const KategoriGula(this.label);
  final String label;
}

KategoriTensi _kategoriSistolik(int s) {
  if (s >= 140) return KategoriTensi.hipertensiTahap2;
  if (s >= 130) return KategoriTensi.hipertensiTahap1;
  if (s >= 120) return KategoriTensi.meningkat;
  return KategoriTensi.normal;
}

KategoriTensi _kategoriDiastolik(int d) {
  if (d >= 90) return KategoriTensi.hipertensiTahap2;
  if (d >= 80) return KategoriTensi.hipertensiTahap1;
  return KategoriTensi.normal;
}

/// Normal: sistolik < 120 dan diastolik < 80.
/// Meningkat: sistolik 120–129 dan diastolik < 80.
/// Hipertensi tahap 1: sistolik 130–139 atau diastolik 80–89.
/// Hipertensi tahap 2: sistolik >= 140 atau diastolik >= 90.
/// Jika sistolik dan diastolik berbeda kategori, dipakai yang lebih tinggi.
KategoriTensi kategoriTensi(int sistolik, int diastolik) {
  final a = _kategoriSistolik(sistolik);
  final b = _kategoriDiastolik(diastolik);
  return a.index >= b.index ? a : b;
}

/// Gula darah puasa: normal < 100, prediabetes 100–125, tinggi >= 126 mg/dL.
KategoriGula kategoriGula(int nilai) {
  if (nilai >= 126) return KategoriGula.tinggi;
  if (nilai >= 100) return KategoriGula.prediabetes;
  return KategoriGula.normal;
}

const int sistolikMin = 70, sistolikMax = 250;
const int diastolikMin = 40, diastolikMax = 150;

const String pesanSistolikRentang = 'Sistolik harus 70–250 mmHg.';
const String pesanDiastolikRentang = 'Diastolik harus 40–150 mmHg.';
const String pesanSistolikLebihBesar =
    'Tidak valid: sistolik harus lebih besar dari diastolik.';

/// Hasil validasi input tekanan darah.
class ValidasiTensi {
  const ValidasiTensi({this.sistolik, this.diastolik, this.umum});

  /// Pesan error khusus field sistolik.
  final String? sistolik;

  /// Pesan error khusus field diastolik.
  final String? diastolik;

  /// Pesan error yang melibatkan kedua angka (sistolik <= diastolik).
  final String? umum;

  bool get valid => sistolik == null && diastolik == null && umum == null;

  /// Semua pesan error, berurutan.
  List<String> get pesan => [?sistolik, ?diastolik, ?umum];
}

/// Validasi: sistolik 70–250, diastolik 40–150, sistolik harus > diastolik.
ValidasiTensi validasiTensi(int sistolik, int diastolik) {
  final eS = (sistolik < sistolikMin || sistolik > sistolikMax)
      ? pesanSistolikRentang
      : null;
  final eD = (diastolik < diastolikMin || diastolik > diastolikMax)
      ? pesanDiastolikRentang
      : null;
  final eU = sistolik <= diastolik ? pesanSistolikLebihBesar : null;
  return ValidasiTensi(sistolik: eS, diastolik: eD, umum: eU);
}

/// Validasi umum untuk angka positif (nadi, gula darah). Null = valid.
String? validasiAngkaPositif(String teks, {required String nama}) {
  final t = teks.trim();
  if (t.isEmpty) return '$nama wajib diisi.';
  final n = int.tryParse(t);
  if (n == null) return '$nama harus berupa angka.';
  if (n <= 0) return '$nama harus lebih dari 0.';
  return null;
}
