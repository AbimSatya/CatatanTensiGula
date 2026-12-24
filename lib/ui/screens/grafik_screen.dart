import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/kategori.dart';
import '../../domain/models.dart';
import '../../domain/statistik.dart';
import '../../state/providers.dart';
import '../format.dart';
import '../icons.dart';
import '../tokens.dart';
import '../widgets.dart';

class GrafikScreen extends ConsumerWidget {
  const GrafikScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(jamProvider)();
    final semua = ref.watch(tensiProvider).value ?? const <TekananDarah>[];
    final data = tensi30Hari(semua, now);
    final awal = awalJendela(now, 30);
    final pad = MediaQuery.paddingOf(context);

    return StatusStyle(
      light: false,
      child: Stack(children: [
        const FormTop(),
        Column(children: [
          SizedBox(height: pad.top),
          const PageTitle('Grafik Tekanan Darah'),
          Expanded(
            child: ListView(
              key: const Key('grafik-list'),
              padding: EdgeInsets.fromLTRB(16, 0, 16, pad.bottom + 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(children: [
                    Expanded(child: Text('30 hari terakhir', style: ts(13, w700, color: K.text2))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: K.shadowCard),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const AppIcon(Ic.calendar, size: 15, color: K.primaryDark),
                        const SizedBox(width: 6),
                        Text(rentang(awal, now), style: ts(12.5, w700, color: K.primaryDark)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 9),
                AppCard(
                  key: const Key('kartu-grafik'),
                  padding: const EdgeInsets.fromLTRB(0, 14, 0, 4),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 4),
                      child: Wrap(spacing: 14, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        _Legend(color: K.chartSis, label: 'Sistolik'),
                        _Legend(color: K.chartDia, label: 'Diastolik'),
                        _Legend(label: 'Zona normal'),
                      ]),
                    ),
                    if (data.isEmpty)
                      SizedBox(
                        height: 206,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              const Circ(Ic.chart, fg: K.primary, bg: K.primarySoft, size: 52, iconSize: 24),
                              const SizedBox(height: 12),
                              Text('Belum ada data', style: ts(15, w800)),
                              const SizedBox(height: 4),
                              Text(
                                'Catat tekanan darah untuk melihat grafik 30 hari terakhir.',
                                textAlign: TextAlign.center,
                                style: ts(12.5, w500, color: K.text2, height: 1.45),
                              ),
                            ]),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 206,
                        width: double.infinity,
                        child: CustomPaint(painter: _ChartPainter(data: data, awal: awal, now: now)),
                      ),
                  ]),
                ),
                const SizedBox(height: 9),
                _Ringkasan(data: data),
                const SizedBox(height: 9),
                const _Acuan(),
              ],
            ),
          ),
        ]),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({this.color, required this.label});
  final Color? color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        if (color != null)
          Container(width: 18, height: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)))
        else
          CustomPaint(size: const Size(16, 12), painter: _ZoneSwatch()),
        const SizedBox(width: 6),
        Text(label, style: ts(12.5, w700, color: K.text2)),
      ]);
}

class _ZoneSwatch extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(3));
    canvas.drawRRect(r, Paint()..color = const Color(0x2E34B254));
    final p = Paint()
      ..color = const Color(0xFF7CC48C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(r.deflate(0.5));
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 4) {
        canvas.drawPath(m.extractPath(d, math.min(d + 2.2, m.length)), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Grafik garis sistolik & diastolik, digambar sama seperti SVG di desain v2
/// (kurva Catmull-Rom, zona normal hijau, garis putus-putus di 80 dan 120).
class _ChartPainter extends CustomPainter {
  _ChartPainter({required this.data, required this.awal, required this.now});
  final List<TekananDarah> data;
  final DateTime awal, now;

  static const _l = 34.0, _top = 10.0, _bot = 180.0;
  static final _label = ts(11, w600, color: K.text3, ls: 0);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width - 12;
    final minV = data.map((e) => e.diastolik).reduce(math.min);
    final maxV = data.map((e) => e.sistolik).reduce(math.max);
    final lo = math.min(60, ((minV - 5) / 20).floor() * 20);
    final hi = math.max(160, ((maxV + 5) / 20).ceil() * 20);
    double y(num v) => _bot - (v - lo) * (_bot - _top) / (hi - lo);
    double x(DateTime t) {
      final i = DateTime(t.year, t.month, t.day).difference(awal).inHours / 24;
      return _l + i.round() * (r - _l) / 29;
    }

    // Zona normal
    final zone = Paint()..color = const Color(0xFF34B254);
    canvas.drawRect(Rect.fromLTRB(_l, y(120), r, _bot), zone..color = const Color(0x1234B254));
    canvas.drawRect(Rect.fromLTRB(_l, y(80), r, _bot), zone..color = const Color(0x1A34B254));

    // Garis bantu + label sumbu Y
    for (var v = lo; v <= hi; v += 20) {
      final yy = y(v);
      final dashed = v == 80 || v == 120;
      final p = Paint()
        ..color = dashed ? const Color(0xFF9ED3A8) : const Color(0xFFE8EDF3)
        ..strokeWidth = 1;
      if (dashed) {
        for (var d = _l; d < r; d += 8) {
          canvas.drawLine(Offset(d, yy), Offset(math.min(d + 4, r), yy), p);
        }
      } else {
        canvas.drawLine(Offset(_l, yy), Offset(r, yy), p);
      }
      _teks(canvas, '$v', Offset(26, yy + 4), TextAlign.right);
    }

    final ps = [for (final e in data) Offset(x(e.waktu), y(e.sistolik))];
    final pd = [for (final e in data) Offset(x(e.waktu), y(e.diastolik))];

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(_l, 4, r, _bot));
    for (final (pts, c, a) in [(ps, K.chartSis, 0.22), (pd, K.chartDia, 0.14)]) {
      final line = _kurva(pts);
      final fill = Path.from(line)
        ..lineTo(pts.last.dx, _bot)
        ..lineTo(pts.first.dx, _bot)
        ..close();
      final b = fill.getBounds();
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.withValues(alpha: a), c.withValues(alpha: 0)],
          ).createShader(b),
      );
    }
    for (final (pts, c) in [(ps, K.chartSis), (pd, K.chartDia)]) {
      canvas.drawPath(
        _kurva(pts),
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();

    // Titik data (lebih besar untuk 7 hari terakhir)
    final awal7 = awalJendela(now, 7);
    for (final (pts, c) in [(ps, K.chartSis), (pd, K.chartDia)]) {
      for (var i = 0; i < pts.length; i++) {
        final rad = data[i].waktu.isBefore(awal7) ? 3.0 : 4.0;
        canvas.drawCircle(pts[i], rad, Paint()..color = Colors.white);
        canvas.drawCircle(
          pts[i],
          rad,
          Paint()
            ..color = c
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
      }
    }

    // Label sumbu X
    for (final (i, align) in [(0, TextAlign.left), (7, TextAlign.center), (14, TextAlign.center), (21, TextAlign.center), (29, TextAlign.right)]) {
      final t = awal.add(Duration(days: i));
      _teks(canvas, tanggalBulan(t), Offset(_l + i * (r - _l) / 29, 199), align);
    }
  }

  /// Kurva halus melewati semua titik (Catmull-Rom → Bezier, tension 1/6).
  Path _kurva(List<Offset> p) {
    final path = Path()..moveTo(p.first.dx, p.first.dy);
    for (var i = 0; i < p.length - 1; i++) {
      final p0 = i == 0 ? p[i] : p[i - 1];
      final p1 = p[i], p2 = p[i + 1];
      final p3 = i + 2 < p.length ? p[i + 2] : p2;
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  /// Menulis teks dengan baseline di [at].dy; [at].dx = titik jangkar sesuai [align].
  void _teks(Canvas canvas, String s, Offset at, TextAlign align) {
    final tp = TextPainter(text: TextSpan(text: s, style: _label), textDirection: TextDirection.ltr)..layout();
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final dx = switch (align) {
      TextAlign.right => at.dx - tp.width,
      TextAlign.center => at.dx - tp.width / 2,
      _ => at.dx,
    };
    tp.paint(canvas, Offset(dx, at.dy - base));
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) => old.data != data || old.now != now;
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.data});
  final List<TekananDarah> data;

  @override
  Widget build(BuildContext context) {
    String? rata, tinggi, rendah;
    if (data.isNotEmpty) {
      final s = (data.fold<int>(0, (a, e) => a + e.sistolik) / data.length).round();
      final d = (data.fold<int>(0, (a, e) => a + e.diastolik) / data.length).round();
      rata = '$s/$d';
      final urut = [...data]..sort((a, b) => a.sistolik != b.sistolik ? a.sistolik.compareTo(b.sistolik) : a.diastolik.compareTo(b.diastolik));
      tinggi = '${urut.last.sistolik}/${urut.last.diastolik}';
      rendah = '${urut.first.sistolik}/${urut.first.diastolik}';
    }
    return AppCard(
      key: const Key('ringkasan-30'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text('Ringkasan 30 Hari', style: ts(14.5, w700)),
          const SizedBox(width: 12),
          Text('sistolik / diastolik', style: ts(11, w600, color: K.text2)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _Stat('Rata-rata', rata)),
          const SizedBox(width: 10),
          Expanded(child: _Stat('Tertinggi', tinggi)),
          const SizedBox(width: 10),
          Expanded(child: _Stat('Terendah', rendah)),
        ]),
        const SizedBox(height: 10),
        Text(
          data.isEmpty ? 'Belum ada catatan tekanan darah dalam 30 hari terakhir.' : 'Berdasarkan ${data.length} catatan tekanan darah.',
          style: ts(11, w500, color: K.text2),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.nilai);
  final String label;
  final String? nilai;

  @override
  Widget build(BuildContext context) {
    final big = ts(23, w800, ls: -0.6);
    final parts = nilai?.split('/');
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(color: K.surfaceAlt, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: ts(12, w600, color: K.text2)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: parts == null
              ? Text('—', style: big.copyWith(color: K.text3))
              : Text.rich(TextSpan(children: [
                  TextSpan(text: parts[0], style: big.copyWith(color: K.chartSis)),
                  TextSpan(text: '/', style: big.copyWith(color: K.text3, fontWeight: w600)),
                  TextSpan(text: parts[1], style: big.copyWith(color: K.chartDia)),
                ])),
        ),
        const SizedBox(height: 2),
        Text('mmHg', style: ts(11, w600, color: K.text2)),
      ]),
    );
  }
}

class _Acuan extends StatelessWidget {
  const _Acuan();

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const CardTitle('Acuan Kategori Tekanan Darah'),
          for (final (k, t) in [
            (KategoriTensi.normal, 'Sistolik < 120 dan diastolik < 80'),
            (KategoriTensi.meningkat, 'Sistolik 120–129 dan diastolik < 80'),
            (KategoriTensi.hipertensiTahap1, 'Sistolik 130–139 atau diastolik 80–89'),
            (KategoriTensi.hipertensiTahap2, 'Sistolik ≥ 140 atau diastolik ≥ 90'),
          ]) ...[
            const SizedBox(height: 7),
            Row(children: [
              Pill(k.label, gayaTensi(k)),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(t, style: ts(12.5, w600, color: K.text2)),
                ),
              ),
            ]),
          ],
          const SizedBox(height: 7),
          Text('Jika sistolik dan diastolik berbeda kategori, dipakai kategori yang lebih tinggi.', style: ts(11, w500, color: K.text2)),
        ]),
      );
}
