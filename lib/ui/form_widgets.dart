import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'format.dart';
import 'icons.dart';
import 'tokens.dart';
import 'widgets.dart';

/// Kerangka layar form: gradien atas, app bar dengan tombol kembali, isi bisa digulir, tombol di bawah.
class FormScaffold extends StatelessWidget {
  const FormScaffold({super.key, required this.title, required this.children, required this.button});
  final String title;
  final List<Widget> children;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return StatusStyle(
      light: false,
      child: Scaffold(
        backgroundColor: K.bg,
        body: Stack(children: [
          const FormTop(),
          Column(children: [
            SizedBox(height: pad.top),
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  Semantics(
                    button: true,
                    label: 'Kembali',
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: const Key('tombol-kembali'),
                      onTap: () => context.canPop() ? context.pop() : context.go('/'),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: K.surface, borderRadius: BorderRadius.circular(14), boxShadow: K.shadowCard),
                        alignment: Alignment.center,
                        child: const AppIcon(Ic.back, size: 22, color: K.text),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(20, w800, ls: -0.4))),
                ]),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 16), children[i]],
                ]),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + math.max(pad.bottom, 16)),
              child: button,
            ),
          ]),
        ]),
      ),
    );
  }
}

/// .field: label + input + teks bantuan.
class Field extends StatelessWidget {
  const Field({super.key, required this.label, required this.child, this.help});
  final String label;
  final Widget child;
  final String? help;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.only(left: 4), child: Text(label, style: ts(13, w600, color: K.text2))),
        const SizedBox(height: 7),
        child,
        if (help != null) ...[
          const SizedBox(height: 7),
          Padding(padding: const EdgeInsets.only(left: 4), child: Text(help!, style: ts(12, w500, color: K.text3))),
        ],
      ]);
}

enum InputState { normal, focused, error }

/// .input: kotak 60px dengan border 1.5px; state fokus/error menambah cincin luar.
class InputBox extends StatelessWidget {
  const InputBox({super.key, required this.child, this.state = InputState.normal, this.onTap});
  final Widget child;
  final InputState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (border, ring, bg) = switch (state) {
      InputState.normal => (K.border, null, K.surface),
      InputState.focused => (K.primary, const Color(0x1F0F8A86), K.surface),
      InputState.error => (K.error, const Color(0x1AD32F2F), const Color(0xFFFFF8F8)),
    };
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [
          if (ring != null) BoxShadow(color: ring, spreadRadius: 4) else const BoxShadow(color: Color(0x080F1B2D), offset: Offset(0, 1), blurRadius: 2),
        ],
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: box);
  }
}

/// Lingkaran ikon kecil di kiri input (.input .pre)
class PreIcon extends StatelessWidget {
  const PreIcon(this.icon, {super.key, required this.bg, this.fg = K.text2, this.iconSize = 20});
  final Ic icon;
  final Color bg, fg;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Circ(icon, fg: fg, bg: bg, size: 34, iconSize: iconSize),
      );
}

/// Input angka (sistolik, diastolik, nadi, gula, usia).
class NumberInput extends StatefulWidget {
  const NumberInput({
    super.key,
    required this.controller,
    required this.suffix,
    this.error = false,
    this.pre,
    this.fontSize = 22,
    this.hint = '',
    this.maxLength = 3,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
  });
  final FocusNode? focusNode;
  final TextEditingController controller;
  final String suffix;
  final bool error;
  final Widget? pre;
  final double fontSize;
  final String hint;
  final int maxLength;
  final TextInputAction textInputAction;

  @override
  State<NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<NumberInput> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  void _ubah() => setState(() {});

  @override
  void initState() {
    super.initState();
    _focus.addListener(_ubah);
  }

  @override
  void dispose() {
    _focus.removeListener(_ubah);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.error ? InputState.error : (_focus.hasFocus ? InputState.focused : InputState.normal);
    final ls = widget.fontSize >= 22 ? -0.5 : -0.2;
    return InputBox(
      state: st,
      onTap: _focus.requestFocus,
      child: Row(children: [
        ?widget.pre,
        Expanded(
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            keyboardType: TextInputType.number,
            textInputAction: widget.textInputAction,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(widget.maxLength)],
            style: ts(widget.fontSize, w700, color: widget.error ? K.error : K.text, ls: ls),
            cursorColor: K.primary,
            decoration: InputDecoration.collapsed(
              hintText: widget.hint,
              hintStyle: ts(widget.fontSize, w700, color: const Color(0xFFC3CBD6), ls: ls),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(widget.suffix, style: ts(13, w600, color: K.text2)),
      ]),
    );
  }
}

/// Input tanggal & waktu (membuka pemilih bawaan).
class TanggalWaktuRow extends StatelessWidget {
  const TanggalWaktuRow({super.key, required this.waktu, required this.onChanged, required this.now});
  final DateTime waktu;
  final DateTime now;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Field(
            label: 'Tanggal',
            child: InputBox(
              key: const Key('input-tanggal'),
              onTap: () async {
                final t = await showDatePicker(
                  context: context,
                  initialDate: waktu,
                  firstDate: DateTime(now.year - 5),
                  lastDate: now,
                  helpText: 'Pilih tanggal',
                );
                if (t != null) onChanged(DateTime(t.year, t.month, t.day, waktu.hour, waktu.minute));
              },
              child: Row(children: [
                Expanded(child: Text(tanggalPendek(waktu), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(17, w700, ls: -0.2))),
                const AppIcon(Ic.calendar, size: 20, color: K.text2),
              ]),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Field(
            label: 'Waktu',
            child: InputBox(
              key: const Key('input-waktu'),
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(waktu),
                  helpText: 'Pilih waktu',
                  builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: child!),
                );
                if (t != null) onChanged(DateTime(waktu.year, waktu.month, waktu.day, t.hour, t.minute));
              },
              child: Row(children: [
                Expanded(child: Text(jam(waktu), style: ts(17, w700, ls: -0.2))),
                const AppIcon(Ic.clock2, size: 20, color: K.text2),
              ]),
            ),
          ),
        ),
      ]);
}

/// .err-msg
class ErrorMsg extends StatelessWidget {
  const ErrorMsg(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(color: K.errorBg, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          const AppIcon(Ic.errorFill, size: 17, color: K.error),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: ts(13, w600, color: K.error))),
        ]),
      );
}

/// Kartu "Kategori Otomatis" dengan skala warna (.preview + .gauge).
class PreviewKategori extends StatelessWidget {
  const PreviewKategori({
    super.key,
    required this.segmen,
    required this.labels,
    this.aktif,
    this.judul,
    this.warnaJudul,
    this.deskripsi,
    this.kosongText = 'Kategori akan muncul setelah nilai sistolik dan diastolik valid.',
  });

  /// Warna titik tiap segmen.
  final List<Color> segmen;
  final List<String> labels;

  /// Indeks segmen aktif. Null = kosong (belum valid).
  final int? aktif;
  final String? judul;
  final Color? warnaJudul;
  final String? deskripsi;
  final String kosongText;

  @override
  Widget build(BuildContext context) {
    final kosong = aktif == null;
    final stripe = kosong ? const Color(0xFFD5DCE5) : segmen[aktif!];
    return Container(
      key: const Key('preview-kategori'),
      decoration: BoxDecoration(
        color: kosong ? const Color(0xFFF8FAFC) : K.surface,
        borderRadius: BorderRadius.circular(K.rXl),
        boxShadow: kosong ? null : K.shadowCard,
      ),
      child: CustomPaint(
        foregroundPainter: kosong ? _DashedBorder() : null,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(K.rXl),
          child: Stack(children: [
            Positioned(left: 0, top: 0, bottom: 0, width: 6, child: ColoredBox(color: stripe)),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  AppIcon(Ic.sparkle, size: 16, color: kosong ? K.text3 : K.primaryDark),
                  const SizedBox(width: 6),
                  Text('KATEGORI OTOMATIS', style: ts(12, w800, color: kosong ? K.text3 : K.primaryDark, ls: 0.6)),
                ]),
                const SizedBox(height: 6),
                Text(kosong ? '—' : judul!, key: const Key('preview-judul'), style: ts(30, w800, color: kosong ? K.text3 : warnaJudul!, ls: -1)),
                const SizedBox(height: 4),
                Text(
                  kosong ? kosongText : '${deskripsi!} Kategori dihitung otomatis dari angka yang kamu masukkan.',
                  style: ts(12.5, w500, color: K.text2, height: 1.45),
                ),
                const SizedBox(height: 26),
                LayoutBuilder(builder: (context, c) {
                  final n = segmen.length;
                  return SizedBox(
                    height: 12,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Row(children: [
                        for (var i = 0; i < n; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: segmen[i].withValues(alpha: kosong ? 0.25 : (i == aktif ? 1 : 0.35)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ],
                      ]),
                      if (!kosong)
                        Positioned(
                          left: c.maxWidth * (aktif! + 0.5) / n - 11,
                          top: -15,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: segmen[aktif!], width: 4),
                              boxShadow: const [BoxShadow(color: Color(0x400F1B2D), offset: Offset(0, 3), blurRadius: 8)],
                            ),
                            alignment: Alignment.center,
                            child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: K.text, shape: BoxShape.circle)),
                          ),
                        ),
                    ]),
                  );
                }),
                const SizedBox(height: 8),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = 0; i < labels.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: ts(10.5, i == aktif ? w800 : w600, color: i == aktif ? K.text : K.text3, height: 1.25),
                      ),
                    ),
                  ],
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(K.rXl)).deflate(0.75);
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = const Color(0xFFD5DCE5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 5, m.length)), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
