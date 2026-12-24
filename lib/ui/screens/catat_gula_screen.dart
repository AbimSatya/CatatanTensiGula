import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/kategori.dart';
import '../../domain/models.dart';
import '../../state/providers.dart';
import '../form_widgets.dart';
import '../format.dart';
import '../icons.dart';
import '../tokens.dart';
import '../widgets.dart';

class CatatGulaScreen extends ConsumerStatefulWidget {
  const CatatGulaScreen({super.key});

  @override
  ConsumerState<CatatGulaScreen> createState() => _CatatGulaScreenState();
}

class _CatatGulaScreenState extends ConsumerState<CatatGulaScreen> {
  final _g = TextEditingController();
  late DateTime _waktu = ref.read(jamProvider)();
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _g.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _g.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _g.text.trim();
    final err = t.isEmpty ? null : validasiAngkaPositif(t, nama: 'Gula darah');
    final valid = t.isNotEmpty && err == null;
    final kat = valid ? kategoriGula(int.parse(t)) : null;
    final now = ref.read(jamProvider)();

    return FormScaffold(
      title: 'Catat Gula Darah Puasa',
      button: GradButton(key: const Key('tombol-simpan'), label: 'Simpan', enabled: valid && !_menyimpan, onTap: _simpan),
      children: [
        Field(
          label: 'Gula darah puasa',
          help: err == null ? 'Diukur setelah puasa minimal 8 jam' : null,
          child: NumberInput(
            key: const Key('input-gula'),
            controller: _g,
            suffix: 'mg/dL',
            error: err != null,
            fontSize: 28,
            hint: '95',
            textInputAction: TextInputAction.done,
            pre: const PreIcon(Ic.drop, bg: K.gulaBg, fg: K.gula, iconSize: 19),
          ),
        ),
        if (err != null) ErrorMsg(err),
        TanggalWaktuRow(waktu: _waktu, now: now, onChanged: (v) => setState(() => _waktu = v)),
        PreviewKategori(
          segmen: const [K.dotNormal, K.dotMeningkat, K.dotTahap2],
          labels: const ['Normal\n< 100', 'Prediabetes\n100–125', 'Tinggi\n≥ 126'],
          aktif: kat?.index,
          judul: kat?.label,
          warnaJudul: kat == null ? null : gayaGula(kat).fg,
          deskripsi: kat == null ? null : deskripsiGula(kat),
          kosongText: 'Kategori akan muncul setelah nilai gula darah puasa diisi.',
        ),
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const CardTitle('Acuan Kategori Gula Darah Puasa'),
            for (final (k, r) in [
              (KategoriGula.normal, '< 100 mg/dL'),
              (KategoriGula.prediabetes, '100–125 mg/dL'),
              (KategoriGula.tinggi, '≥ 126 mg/dL'),
            ]) ...[
              const SizedBox(height: 10),
              Row(children: [
                Pill(k.label, gayaGula(k)),
                const Spacer(),
                Text(r, style: ts(13.5, w600, color: K.text2)),
              ]),
            ],
          ]),
        ),
      ],
    );
  }

  Future<void> _simpan() async {
    setState(() => _menyimpan = true);
    final g = GulaDarah(nilai: int.parse(_g.text), waktu: _waktu);
    await ref.read(aksiProvider).tambahGula(g);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tersimpan: ${g.nilai} mg/dL · ${g.kategori.label}')),
    );
    context.canPop() ? context.pop() : context.go('/');
  }
}
