import 'models.dart';

DateTime awalHari(DateTime t) => DateTime(t.year, t.month, t.day);

/// Awal jendela N hari terakhir (termasuk hari ini).
DateTime awalJendela(DateTime sekarang, int hari) =>
    awalHari(sekarang).subtract(Duration(days: hari - 1));

bool dalamJendela(DateTime waktu, DateTime sekarang, int hari) =>
    !waktu.isBefore(awalJendela(sekarang, hari)) && !waktu.isAfter(sekarang);

class RataTensi {
  const RataTensi({required this.sistolik, required this.diastolik, required this.nadi, required this.jumlah});
  final int sistolik;
  final int diastolik;
  final int nadi;
  final int jumlah;
}

class RataGula {
  const RataGula({required this.nilai, required this.jumlah});
  final int nilai;
  final int jumlah;
}

int _bulat(num total, int n) => (total / n).round();

/// Rata-rata tekanan darah 7 hari terakhir (hari ini + 6 hari sebelumnya).
/// Mengembalikan null bila tidak ada catatan.
RataTensi? rataTensi7Hari(List<TekananDarah> data, DateTime sekarang) {
  final d = data.where((e) => dalamJendela(e.waktu, sekarang, 7)).toList();
  if (d.isEmpty) return null;
  return RataTensi(
    sistolik: _bulat(d.fold<int>(0, (a, e) => a + e.sistolik), d.length),
    diastolik: _bulat(d.fold<int>(0, (a, e) => a + e.diastolik), d.length),
    nadi: _bulat(d.fold<int>(0, (a, e) => a + e.nadi), d.length),
    jumlah: d.length,
  );
}

/// Rata-rata gula darah puasa 7 hari terakhir. Null bila tidak ada catatan.
RataGula? rataGula7Hari(List<GulaDarah> data, DateTime sekarang) {
  final d = data.where((e) => dalamJendela(e.waktu, sekarang, 7)).toList();
  if (d.isEmpty) return null;
  return RataGula(nilai: _bulat(d.fold<int>(0, (a, e) => a + e.nilai), d.length), jumlah: d.length);
}

/// Catatan tekanan darah 30 hari terakhir, urut dari terlama.
List<TekananDarah> tensi30Hari(List<TekananDarah> data, DateTime sekarang) {
  final d = data.where((e) => dalamJendela(e.waktu, sekarang, 30)).toList()
    ..sort((a, b) => a.waktu.compareTo(b.waktu));
  return d;
}
