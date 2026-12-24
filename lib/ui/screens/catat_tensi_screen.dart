import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/kategori.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';
import '../form_widgets.dart';
import '../format.dart';
import '../icons.dart';
import '../widgets.dart';
import '../tokens.dart';

class CatatTensiScreen extends ConsumerStatefulWidget {
  const CatatTensiScreen({super.key});

  @override
  ConsumerState<CatatTensiScreen> createState() => _CatatTensiScreenState();
}

/// Angka yang masih bisa jadi valid kalau pengguna menambah satu digit lagi (sedang mengetik).
bool _belumSelesai(String t, int min, int max, FocusNode f) {
  final v = int.tryParse(t);
  if (v == null) return true;
  return f.hasFocus && v < min && t.length < 3 && v * 10 <= max;
}

class _CatatTensiScreenState extends ConsumerState<CatatTensiScreen> {
  final _s = TextEditingController(), _d = TextEditingController(), _n = TextEditingController();
  final _fs = FocusNode(), _fd = FocusNode(), _fn = FocusNode();
  late DateTime _waktu = ref.read(jamProvider)();
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_s, _d, _n]) {
      c.addListener(() => setState(() {}));
    }
    for (final f in [_fs, _fd, _fn]) {
      f.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_s, _d, _n]) {
      c.dispose();
    }
    for (final f in [_fs, _fd, _fn]) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = _s.text.trim(), dt = _d.text.trim(), nt = _n.text.trim();
    ValidasiTensi? v;
    if (!_belumSelesai(st, sistolikMin, sistolikMax, _fs) && !_belumSelesai(dt, diastolikMin, diastolikMax, _fd)) {
      v = validasiTensi(int.parse(st), int.parse(dt));
    }
    final valid = v?.valid ?? false;
    final errS = v != null && (v.sistolik != null || v.umum != null);
    final errD = v != null && (v.diastolik != null || v.umum != null);
    final errN = nt.isNotEmpty ? validasiAngkaPositif(nt, nama: 'Nadi') : null;
    final kat = valid ? kategoriTensi(int.parse(st), int.parse(dt)) : null;
    final bisaSimpan = valid && nt.isNotEmpty && errN == null && !_menyimpan;
    final now = ref.read(jamProvider)();

    return FormScaffold(
      title: 'Catat Tekanan Darah',
      button: GradButton(key: const Key('tombol-simpan'), label: 'Simpan', enabled: bisaSimpan, onTap: _simpan),
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Field(
                label: 'Sistolik',
                help: errS ? null : 'Rentang 70–250',
                child: NumberInput(key: const Key('input-sistolik'), controller: _s, focusNode: _fs, suffix: 'mmHg', error: errS, hint: '120'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Field(
                label: 'Diastolik',
                help: errD ? null : 'Rentang 40–150',
                child: NumberInput(key: const Key('input-diastolik'), controller: _d, focusNode: _fd, suffix: 'mmHg', error: errD, hint: '80'),
              ),
            ),
          ]),
          if (v != null && !v.valid)
            for (final p in v.pesan) ...[const SizedBox(height: 10), ErrorMsg(p, key: Key('error-${v.pesan.indexOf(p)}'))],
        ]),
        Field(
          label: 'Nadi',
          child: NumberInput(
            key: const Key('input-nadi'),
            controller: _n,
            focusNode: _fn,
            suffix: 'bpm',
            error: errN != null,
            hint: '75',
            textInputAction: TextInputAction.done,
            pre: const PreIcon(Ic.pulse, bg: K.tensiBg, fg: K.tensi, iconSize: 15),
          ),
        ),
        if (errN != null) Padding(padding: const EdgeInsets.only(top: 0), child: ErrorMsg(errN)),
        TanggalWaktuRow(waktu: _waktu, now: now, onChanged: (t) => setState(() => _waktu = t)),
        PreviewKategori(
          segmen: const [K.dotNormal, K.dotMeningkat, K.dotTahap1, K.dotTahap2],
          labels: const ['Normal', 'Meningkat', 'Hipertensi\ntahap 1', 'Hipertensi\ntahap 2'],
          aktif: kat?.index,
          judul: kat?.label,
          warnaJudul: kat == null ? null : gayaTensi(kat).fg,
          deskripsi: kat == null ? null : deskripsiTensi(kat),
        ),
      ],
    );
  }

  Future<void> _simpan() async {
    setState(() => _menyimpan = true);
    final t = TekananDarah(sistolik: int.parse(_s.text), diastolik: int.parse(_d.text), nadi: int.parse(_n.text), waktu: _waktu);
    await ref.read(aksiProvider).tambahTensi(t);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tersimpan: ${t.sistolik}/${t.diastolik} mmHg · ${t.kategori.label}')),
    );
    context.canPop() ? context.pop() : context.go('/');
  }
}
