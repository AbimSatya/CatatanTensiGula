import 'kategori.dart';

class Profil {
  const Profil({required this.nama, required this.usia, required this.jenisKelamin});

  final String nama;
  final int? usia;
  final String? jenisKelamin; // 'Laki-laki' / 'Perempuan'

  static const jenisKelaminPilihan = ['Laki-laki', 'Perempuan'];
}

class TekananDarah {
  const TekananDarah({
    this.id,
    required this.sistolik,
    required this.diastolik,
    required this.nadi,
    required this.waktu,
  });

  final int? id;
  final int sistolik;
  final int diastolik;
  final int nadi;
  final DateTime waktu;

  KategoriTensi get kategori => kategoriTensi(sistolik, diastolik);
}

class GulaDarah {
  const GulaDarah({this.id, required this.nilai, required this.waktu});

  final int? id;
  final int nilai;
  final DateTime waktu;

  KategoriGula get kategori => kategoriGula(nilai);
}
