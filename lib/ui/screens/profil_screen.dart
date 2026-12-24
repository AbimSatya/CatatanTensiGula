import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../state/providers.dart';
import '../form_widgets.dart';
import '../icons.dart';
import '../tokens.dart';
import '../widgets.dart';

class ProfilScreen extends ConsumerStatefulWidget {
  const ProfilScreen({super.key});

  @override
  ConsumerState<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends ConsumerState<ProfilScreen> {
  final _nama = TextEditingController(), _usia = TextEditingController();
  final _fNama = FocusNode();
  String? _jk;
  bool _terisi = false;

  @override
  void initState() {
    super.initState();
    _nama.addListener(() => setState(() {}));
    _usia.addListener(() => setState(() {}));
    _fNama.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nama.dispose();
    _usia.dispose();
    _fNama.dispose();
    super.dispose();
  }

  void _isiDari(Profil? p) {
    if (_terisi || p == null) return;
    _terisi = true;
    _nama.text = p.nama;
    _usia.text = p.usia?.toString() ?? '';
    _jk = p.jenisKelamin;
  }

  @override
  Widget build(BuildContext context) {
    final profilAsync = ref.watch(profilProvider);
    if (profilAsync.hasValue) _isiDari(profilAsync.value);
    final nTensi = ref.watch(tensiProvider).value?.length ?? 0;
    final nGula = ref.watch(gulaProvider).value?.length ?? 0;
    final pad = MediaQuery.paddingOf(context);
    final top = pad.top;
    final nama = _nama.text.trim();
    final usia = int.tryParse(_usia.text.trim());

    return StatusStyle(
      light: true,
      child: SingleChildScrollView(
        key: const Key('profil-scroll'),
        child: Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: top + 158,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
              child: DecoratedBox(
                decoration: const BoxDecoration(gradient: K.headerGrad),
                child: Stack(children: [
                  Positioned(right: -70, top: top - 132, child: const Deco(size: 220)),
                  Positioned(left: -40, top: top + 48, child: const Deco(size: 120, opacity: 0.06)),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: top + 14,
                    child: Text('Profil Pengguna', textAlign: TextAlign.center, style: ts(20, w800, color: Colors.white, ls: -0.4)),
                  ),
                ]),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, top + 80, 16, pad.bottom + 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _Kepala(nama: nama, usia: usia, jk: _jk),
              const SizedBox(height: 12),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const CardTitle('Data Diri'),
                  const SizedBox(height: 12),
                  Field(
                    label: 'Nama',
                    child: InputBox(
                      key: const Key('input-nama'),
                      state: _fNama.hasFocus ? InputState.focused : InputState.normal,
                      onTap: _fNama.requestFocus,
                      child: Row(children: [
                        const PreIcon(Ic.personLine, bg: K.primarySoft),
                        Expanded(
                          child: TextField(
                            controller: _nama,
                            focusNode: _fNama,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            style: ts(16, w700, ls: -0.2),
                            decoration: InputDecoration.collapsed(
                              hintText: 'Nama kamu',
                              hintStyle: ts(16, w700, color: const Color(0xFFC3CBD6), ls: -0.2),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Field(
                        label: 'Usia',
                        child: NumberInput(
                          key: const Key('input-usia'),
                          controller: _usia,
                          suffix: 'tahun',
                          fontSize: 16,
                          hint: '20',
                          pre: const PreIcon(Ic.cake, bg: K.blueSoft),
                          textInputAction: TextInputAction.done,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Field(
                        label: 'Jenis kelamin',
                        child: InputBox(
                          key: const Key('input-jenis-kelamin'),
                          onTap: _pilihJk,
                          child: Row(children: [
                            PreIcon(_jk == 'Perempuan' ? Ic.female : Ic.male, bg: const Color(0xFFFFF1E6)),
                            Expanded(
                              child: Text(
                                _jk ?? 'Pilih',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ts(16, w700, color: _jk == null ? const Color(0xFFC3CBD6) : K.text, ls: -0.2),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  GradButton(key: const Key('tombol-simpan-profil'), label: 'Simpan Profil', enabled: nama.isNotEmpty, onTap: _simpan),
                ]),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _Jumlah(circ: const CircTensi(), n: nTensi, label: 'catatan tekanan darah')),
                const SizedBox(width: 12),
                Expanded(child: _Jumlah(circ: const CircGula(), n: nGula, label: 'catatan gula darah puasa')),
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(color: const Color(0xFFE9F1FB), borderRadius: BorderRadius.circular(16)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.only(top: 1), child: AppIcon(Ic.info, size: 16, color: K.text2)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: 'Catatan: ', style: ts(12.5, w700, height: 1.45)),
                        const TextSpan(
                          text: 'Aplikasi ini dibuat untuk latihan dan bukan alat diagnosis medis. Kategori yang ditampilkan hanya bersifat informatif.',
                        ),
                      ]),
                      style: ts(12.5, w500, color: K.text2, height: 1.45),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Future<void> _pilihJk() async {
    FocusScope.of(context).unfocus();
    final v = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: K.border, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 14),
            Padding(padding: const EdgeInsets.only(left: 4), child: Text('Jenis kelamin', style: ts(16, w800))),
            const SizedBox(height: 10),
            for (final o in Profil.jenisKelaminPilihan)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InputBox(
                  key: Key('pilih-${o.toLowerCase()}'),
                  state: o == _jk ? InputState.focused : InputState.normal,
                  onTap: () => Navigator.pop(c, o),
                  child: Row(children: [
                    PreIcon(o == 'Perempuan' ? Ic.female : Ic.male, bg: const Color(0xFFFFF1E6)),
                    Expanded(child: Text(o, style: ts(16, w700, ls: -0.2))),
                    if (o == _jk) const AppIcon(Ic.check, size: 20, color: K.primary),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
    if (v != null) setState(() => _jk = v);
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    final usia = int.tryParse(_usia.text.trim());
    await ref.read(aksiProvider).simpanProfil(
          Profil(nama: _nama.text.trim(), usia: (usia == null || usia <= 0) ? null : usia, jenisKelamin: _jk),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil disimpan')));
  }
}

class _Kepala extends StatelessWidget {
  const _Kepala({required this.nama, required this.usia, required this.jk});
  final String nama;
  final int? usia;
  final String? jk;

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        AppCard(
          shadow: K.shadowFloat,
          padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
          child: Column(children: [
            const SizedBox(height: 8),
            Text(
              nama.isEmpty ? 'Profil kamu' : nama,
              key: const Key('profil-nama'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(24, w800, ls: -0.6, color: nama.isEmpty ? K.text3 : K.text),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              if (usia != null && usia! > 0) InfoChip(Ic.cake, '$usia tahun', weight: w700, padX: 11),
              if (jk != null) InfoChip(jk == 'Perempuan' ? Ic.female : Ic.male, jk!, weight: w700, padX: 11),
              if ((usia == null || usia! <= 0) && jk == null) InfoChip(Ic.info, 'Lengkapi data diri di bawah', weight: w700, padX: 11),
            ]),
          ]),
        ),
        Positioned(
          top: -44,
          child: Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x290F2850), offset: Offset(0, 8), blurRadius: 18)],
            ),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0E9489), Color(0xFF2563EB)]),
              ),
              alignment: Alignment.center,
              child: nama.isEmpty
                  ? const AppIcon(Ic.person, size: 44, color: Colors.white)
                  : Text(nama.characters.first.toUpperCase(), style: ts(40, w800, color: Colors.white)),
            ),
          ),
        ),
      ]);
}

class _Jumlah extends StatelessWidget {
  const _Jumlah({required this.circ, required this.n, required this.label});
  final Widget circ;
  final int n;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(K.rLg), boxShadow: K.shadowCard),
        child: Row(children: [
          circ,
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$n', style: ts(24, w800, ls: -0.6, height: 1.05)),
              Text(label, style: ts(11.5, w600, color: K.text2, height: 1.25)),
            ]),
          ),
        ]),
      );
}
