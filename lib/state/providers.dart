import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository.dart';
import '../domain/models.dart';

/// Di-override di main() dengan SqfliteRepository.
final repositoryProvider = Provider<CatatanRepository>(
  (ref) => throw UnimplementedError('repositoryProvider harus di-override'),
);

/// Jam aplikasi (bisa di-override untuk tes/screenshot).
final jamProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final profilProvider = FutureProvider<Profil?>((ref) => ref.watch(repositoryProvider).getProfil());

/// Semua catatan tekanan darah, terbaru dulu.
final tensiProvider = FutureProvider<List<TekananDarah>>((ref) => ref.watch(repositoryProvider).getTensi());

/// Semua catatan gula darah puasa, terbaru dulu.
final gulaProvider = FutureProvider<List<GulaDarah>>((ref) => ref.watch(repositoryProvider).getGula());

/// Aksi tulis: simpan lalu muat ulang provider terkait.
class CatatanAksi {
  CatatanAksi(this.ref);
  final Ref ref;

  Future<void> tambahTensi(TekananDarah t) async {
    await ref.read(repositoryProvider).tambahTensi(t);
    ref.invalidate(tensiProvider);
  }

  Future<void> tambahGula(GulaDarah g) async {
    await ref.read(repositoryProvider).tambahGula(g);
    ref.invalidate(gulaProvider);
  }

  Future<void> simpanProfil(Profil p) async {
    await ref.read(repositoryProvider).simpanProfil(p);
    ref.invalidate(profilProvider);
  }
}

final aksiProvider = Provider<CatatanAksi>((ref) => CatatanAksi(ref));
