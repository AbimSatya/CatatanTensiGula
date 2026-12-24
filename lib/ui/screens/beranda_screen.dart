import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/statistik.dart';
import '../../state/providers.dart';
import '../format.dart';
import '../icons.dart';
import '../tokens.dart';
import '../widgets.dart';

class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(jamProvider)();
    final profil = ref.watch(profilProvider).value;
    final tensi = ref.watch(tensiProvider).value ?? const <TekananDarah>[];
    final gula = ref.watch(gulaProvider).value ?? const <GulaDarah>[];
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final nama = (profil?.nama ?? '').trim();

    return StatusStyle(
      light: true,
      child: SingleChildScrollView(
        key: const Key('beranda-scroll'),
        child: Stack(children: [
          Positioned(left: 0, right: 0, top: 0, height: top + 164, child: _Hero(top: top, now: now, nama: nama)),
          Padding(
            padding: EdgeInsets.fromLTRB(16, top + 108, 16, bottom + 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _KartuTensi(data: tensi.isEmpty ? null : tensi.first, now: now),
              const SizedBox(height: 9),
              _KartuGula(data: gula.isEmpty ? null : gula.first, now: now),
              const SizedBox(height: 9),
              _KartuRata(rt: rataTensi7Hari(tensi, now), rg: rataGula7Hari(gula, now), now: now),
              const SizedBox(height: 9),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: _Aksi(
                    key: const Key('aksi-catat-tensi'),
                    utama: true,
                    icon: Ic.heart,
                    label: 'Catat Tekanan\nDarah',
                    onTap: () => context.push('/catat-tensi'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Aksi(
                    key: const Key('aksi-catat-gula'),
                    utama: false,
                    icon: Ic.drop,
                    label: 'Catat Gula\nDarah Puasa',
                    onTap: () => context.push('/catat-gula'),
                  ),
                ),
              ]),
              const SizedBox(height: 9),
              const Disclaimer(),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.top, required this.now, required this.nama});
  final double top;
  final DateTime now;
  final String nama;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: K.headerGrad),
          child: Stack(children: [
            Positioned(right: -70, top: top - 122, child: const Deco(size: 220)),
            Positioned(right: 60, top: top + 58, child: const Deco(size: 140, opacity: 0.06)),
            Positioned(
              left: 20,
              right: 20,
              top: top + 14,
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tanggalPanjang(now), style: ts(13, w600, color: Colors.white.withValues(alpha: 0.85))),
                    const SizedBox(height: 4),
                    Text(
                      nama.isEmpty ? 'Halo!' : 'Halo, ${nama.split(' ').first}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(28, w800, color: Colors.white, ls: -0.8),
                    ),
                  ]),
                ),
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.22),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 2),
                  ),
                  alignment: Alignment.center,
                  child: nama.isEmpty
                      ? const AppIcon(Ic.person, size: 22, color: Colors.white)
                      : Text(nama.characters.first.toUpperCase(), style: ts(19, w800, color: Colors.white)),
                ),
              ]),
            ),
          ]),
        ),
      );
}

TextStyle get _big => ts(44, w800, ls: -1.8, height: 1);

class _KartuTensi extends StatelessWidget {
  const _KartuTensi({required this.data, required this.now});
  final TekananDarah? data;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final d = data;
    return AppCard(
      key: const Key('kartu-tensi-terakhir'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      shadow: K.shadowFloat,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: CardTitle('Tekanan Darah Terakhir', leading: CircTensi())),
          if (d != null) Pill(d.kategori.label, gayaTensi(d.kategori)),
        ]),
        const SizedBox(height: 14),
        if (d == null)
          _Kosong('Belum ada catatan tekanan darah.')
        else ...[
          ValueRow('${d.sistolik}/${d.diastolik}', 'mmHg', style: _big),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            InfoChip(Ic.pulse, 'Nadi ${d.nadi} bpm', iconSize: 15),
            InfoChip(Ic.clock, waktuRelatif(d.waktu, now)),
          ]),
        ],
      ]),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text('—', style: _big.copyWith(color: K.text3)),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: ts(12.5, w500, color: K.text2))),
      ]);
}

class _KartuGula extends StatelessWidget {
  const _KartuGula({required this.data, required this.now});
  final GulaDarah? data;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final d = data;
    return AppCard(
      key: const Key('kartu-gula-terakhir'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: CardTitle('Gula Darah Puasa Terakhir', leading: CircGula(), fit: true)),
          if (d != null) ...[const SizedBox(width: 6), Pill(d.kategori.label, gayaGula(d.kategori))],
        ]),
        const SizedBox(height: 12),
        if (d == null)
          _Kosong('Belum ada catatan gula darah puasa.')
        else
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            ValueRow('${d.nilai}', 'mg/dL', style: _big),
            const Spacer(),
            InfoChip(Ic.clock, waktuRelatif(d.waktu, now)),
          ]),
      ]),
    );
  }
}

class _KartuRata extends StatelessWidget {
  const _KartuRata({required this.rt, required this.rg, required this.now});
  final RataTensi? rt;
  final RataGula? rg;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final awal = awalJendela(now, 7);
    return AppCard(
      key: const Key('kartu-rata-7'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(children: [
        Row(children: [
          const Expanded(
            child: CardTitle('Rata-rata 7 Hari', leading: Circ(Ic.trend, fg: K.primary, bg: K.primarySoft, size: 34)),
          ),
          Text(rentang(awal, now), style: ts(12, w600, color: K.text2)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: _RataItem(
              tint: const Color(0xFFFFF4F4),
              label: 'Tekanan darah',
              value: rt == null ? '—' : '${rt!.sistolik}/${rt!.diastolik}',
              unit: 'mmHg',
              jumlah: rt?.jumlah ?? 0,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _RataItem(
              tint: const Color(0xFFF5F2FD),
              label: 'Gula darah puasa',
              value: rg == null ? '—' : '${rg!.nilai}',
              unit: 'mg/dL',
              jumlah: rg?.jumlah ?? 0,
            ),
          ),
        ]),
      ]),
    );
  }
}

class _RataItem extends StatelessWidget {
  const _RataItem({required this.tint, required this.label, required this.value, required this.unit, required this.jumlah});
  final Color tint;
  final String label, value, unit;
  final int jumlah;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: ts(12, w600, color: K.text2)),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: ValueRow(value, unit, style: ts(26, w800, ls: -0.8)),
          ),
          const SizedBox(height: 3),
          Text(jumlah == 0 ? 'Belum ada catatan' : '$jumlah catatan', style: ts(11, FontWeight.w400, color: K.text2)),
        ]),
      );
}

class _Aksi extends StatelessWidget {
  const _Aksi({super.key, required this.utama, required this.icon, required this.label, required this.onTap});
  final bool utama;
  final Ic icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = utama ? Colors.white : K.text;
    return Semantics(
      button: true,
      label: label.replaceAll('\n', ' '),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 98),
        decoration: BoxDecoration(
          gradient: utama
              ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0E9489), Color(0xFF1D6FD6)])
              : null,
          color: utama ? null : Colors.white,
          borderRadius: BorderRadius.circular(K.rLg),
          border: utama ? null : Border.all(color: const Color(0xFFE3DCF9), width: 1.5),
          boxShadow: utama ? const [BoxShadow(color: Color(0x47146EAA), offset: Offset(0, 10), blurRadius: 20)] : K.shadowCard,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(K.rLg),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(utama ? 14 : 12.5),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Circ(icon, fg: utama ? Colors.white : K.gula, bg: utama ? Colors.white.withValues(alpha: 0.2) : K.gulaBg, size: 40),
                  const Spacer(),
                  Circ(Ic.plus, fg: utama ? Colors.white : const Color(0xFF5B3FC4), bg: utama ? Colors.white.withValues(alpha: 0.22) : const Color(0xFFF1EDFC), size: 30, iconSize: 18),
                ]),
                Text(label, style: ts(15.5, w800, color: fg, ls: -0.3, height: 1.25)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
