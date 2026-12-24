import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/statistik.dart';
import '../../state/providers.dart';
import '../format.dart';
import '../icons.dart';
import '../tokens.dart';
import '../widgets.dart';

enum Filter { semua, tensi, gula }

class RiwayatScreen extends ConsumerStatefulWidget {
  const RiwayatScreen({super.key});

  @override
  ConsumerState<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends ConsumerState<RiwayatScreen> {
  Filter _filter = Filter.semua;

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(jamProvider)();
    final tensi = ref.watch(tensiProvider).value ?? const <TekananDarah>[];
    final gula = ref.watch(gulaProvider).value ?? const <GulaDarah>[];
    final pad = MediaQuery.paddingOf(context);

    final items = <(DateTime, Widget)>[
      if (_filter != Filter.gula) for (final t in tensi) (t.waktu, _RecTensi(t)),
      if (_filter != Filter.tensi) for (final g in gula) (g.waktu, _RecGula(g)),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    final groups = <DateTime, List<Widget>>{};
    for (final (w, wd) in items) {
      groups.putIfAbsent(DateTime(w.year, w.month, w.day), () => []).add(wd);
    }

    return StatusStyle(
      light: false,
      child: Stack(children: [
        const FormTop(),
        Column(children: [
          SizedBox(height: pad.top),
          const PageTitle('Riwayat'),
          Expanded(
            child: ListView(
              key: const Key('riwayat-list'),
              padding: EdgeInsets.fromLTRB(16, 0, 16, pad.bottom + 12),
              children: [
                _Segment(nilai: _filter, onChanged: (f) => setState(() => _filter = f)),
                const SizedBox(height: 8),
                _RataCard(rt: rataTensi7Hari(tensi, now), rg: rataGula7Hari(gula, now), awal: awalJendela(now, 7), now: now),
                const SizedBox(height: 8),
                if (groups.isEmpty)
                  EmptyCard(
                    icon: Ic.history,
                    title: 'Belum ada catatan',
                    subtitle: switch (_filter) {
                      Filter.semua => 'Catatan tekanan darah dan gula darah puasa kamu akan muncul di sini.',
                      Filter.tensi => 'Catatan tekanan darah kamu akan muncul di sini.',
                      Filter.gula => 'Catatan gula darah puasa kamu akan muncul di sini.',
                    },
                  ),
                for (final e in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
                    child: Text(
                      samaHari(e.key, now) ? 'Hari ini · ${tanggalHari(e.key)}' : tanggalHari(e.key),
                      style: ts(12, w800, color: K.text2, ls: 0.1),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(color: K.surface, borderRadius: BorderRadius.circular(K.rLg), boxShadow: K.shadowCard),
                    child: Column(children: [
                      for (var i = 0; i < e.value.length; i++)
                        Container(
                          decoration: i == 0 ? null : const BoxDecoration(border: Border(top: BorderSide(color: K.border))),
                          child: e.value[i],
                        ),
                    ]),
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
        ]),
      ]),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.nilai, required this.onChanged});
  final Filter nilai;
  final ValueChanged<Filter> onChanged;

  static const _label = {Filter.semua: 'Semua', Filter.tensi: 'Tekanan Darah', Filter.gula: 'Gula Darah'};

  @override
  Widget build(BuildContext context) => Container(
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: const Color(0xFFE7ECF2), borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          for (final f in Filter.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: f == nilai,
                label: _label[f],
                excludeSemantics: true,
                child: GestureDetector(
                  key: Key('filter-${f.name}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      color: f == nilai ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: f == nilai ? const [BoxShadow(color: Color(0x1A0F1B2D), offset: Offset(0, 2), blurRadius: 6)] : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(_label[f]!, style: ts(13.5, w700, color: f == nilai ? K.primaryDark : K.text2)),
                  ),
                ),
              ),
            ),
        ]),
      );
}

class _RataCard extends StatelessWidget {
  const _RataCard({required this.rt, required this.rg, required this.awal, required this.now});
  final RataTensi? rt;
  final RataGula? rg;
  final DateTime awal, now;

  @override
  Widget build(BuildContext context) {
    final white85 = Colors.white.withValues(alpha: 0.85);
    Widget item(String label, String val, String unit) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: ts(12, w600, color: white85)),
            const SizedBox(height: 1),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text(val, style: ts(26, w800, color: Colors.white, ls: -0.8)),
              const SizedBox(width: 4),
              Text(unit, style: ts(12, w600, color: white85, ls: 0)),
            ]),
          ]),
        );
    return Container(
      key: const Key('riwayat-rata'),
      decoration: BoxDecoration(
        gradient: K.headerGrad,
        borderRadius: BorderRadius.circular(K.rLg),
        boxShadow: const [BoxShadow(color: Color(0x401464AA), offset: Offset(0, 10), blurRadius: 22)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(K.rLg),
        child: Stack(children: [
          const Positioned(right: -50, top: -70, child: Deco(size: 160, opacity: 0.10)),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 13),
            child: Column(children: [
              Row(children: [
                const AppIcon(Ic.trend, size: 17, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Rata-rata 7 Hari', style: ts(14, w800, color: Colors.white))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(999)),
                  child: Text(rentang(awal, now), style: ts(12, w600, color: Colors.white)),
                ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                item('Tekanan darah', rt == null ? '—' : '${rt!.sistolik}/${rt!.diastolik}', 'mmHg'),
                Container(width: 1, height: 40, margin: const EdgeInsets.symmetric(horizontal: 16), color: Colors.white.withValues(alpha: 0.3)),
                item('Gula darah puasa', rg == null ? '—' : '${rg!.nilai}', 'mg/dL'),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Rec extends StatelessWidget {
  const _Rec({required this.circ, required this.value, required this.unit, required this.sub, required this.badge});
  final Widget circ, badge;
  final String value, unit, sub;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        child: Row(children: [
          circ,
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ValueRow(value, unit, gap: 5, style: ts(21, w800, ls: -0.6)),
              const SizedBox(height: 1),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, w500, color: K.text2)),
            ]),
          ),
          const SizedBox(width: 8),
          badge,
        ]),
      );
}

class _RecTensi extends StatelessWidget {
  const _RecTensi(this.t);
  final TekananDarah t;

  @override
  Widget build(BuildContext context) => _Rec(
        circ: const CircTensi(size: 34),
        value: '${t.sistolik}/${t.diastolik}',
        unit: 'mmHg',
        sub: '${jam(t.waktu)} · Nadi ${t.nadi} bpm',
        badge: Pill(t.kategori.label, gayaTensi(t.kategori)),
      );
}

class _RecGula extends StatelessWidget {
  const _RecGula(this.g);
  final GulaDarah g;

  @override
  Widget build(BuildContext context) => _Rec(
        circ: const CircGula(size: 34),
        value: '${g.nilai}',
        unit: 'mg/dL',
        sub: 'Gula darah puasa · ${jam(g.waktu)}',
        badge: Pill(g.kategori.label, gayaGula(g.kategori)),
      );
}
