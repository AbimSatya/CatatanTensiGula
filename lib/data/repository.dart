import '../domain/models.dart';

/// Sumber data catatan. Implementasi produksi memakai sqflite (lokal di HP).
abstract class CatatanRepository {
  Future<Profil?> getProfil();
  Future<void> simpanProfil(Profil profil);
  Future<List<TekananDarah>> getTensi();
  Future<void> tambahTensi(TekananDarah t);
  Future<List<GulaDarah>> getGula();
  Future<void> tambahGula(GulaDarah g);
}

/// Implementasi di memori (untuk tes dan screenshot).
class MemoryRepository implements CatatanRepository {
  MemoryRepository({Profil? profil, List<TekananDarah>? tensi, List<GulaDarah>? gula})
      : _profilAwal = profil,
        _tensi = [...?tensi],
        _gula = [...?gula];

  final Profil? _profilAwal;
  late Profil? _profil = _profilAwal;
  final List<TekananDarah> _tensi;
  final List<GulaDarah> _gula;

  @override
  Future<Profil?> getProfil() async => _profil;
  @override
  Future<void> simpanProfil(Profil profil) async => _profil = profil;
  @override
  Future<List<TekananDarah>> getTensi() async =>
      [..._tensi]..sort((a, b) => b.waktu.compareTo(a.waktu));
  @override
  Future<void> tambahTensi(TekananDarah t) async => _tensi.add(t);
  @override
  Future<List<GulaDarah>> getGula() async =>
      [..._gula]..sort((a, b) => b.waktu.compareTo(a.waktu));
  @override
  Future<void> tambahGula(GulaDarah g) async => _gula.add(g);
}
