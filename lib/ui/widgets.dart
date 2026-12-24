import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'format.dart';
import 'icons.dart';
import 'tokens.dart';

/// .card
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.shadow = K.shadowCard, this.radius = K.rLg});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final List<BoxShadow> shadow;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(color: K.surface, borderRadius: BorderRadius.circular(radius), boxShadow: shadow),
        child: child,
      );
}

/// .circ (ikon dalam lingkaran)
class Circ extends StatelessWidget {
  const Circ(this.icon, {super.key, required this.fg, required this.bg, this.size = 38, this.iconSize = 19});
  final Ic icon;
  final Color fg, bg;
  final double size, iconSize;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: AppIcon(icon, size: iconSize, color: fg),
      );
}

class CircTensi extends Circ {
  const CircTensi({super.key, super.size}) : super(Ic.heart, fg: K.tensi, bg: K.tensiBg);
}

class CircGula extends Circ {
  const CircGula({super.key, super.size}) : super(Ic.drop, fg: K.gula, bg: K.gulaBg);
}

/// .badge (pil kategori dengan titik)
class Pill extends StatelessWidget {
  const Pill(this.label, this.gaya, {super.key});
  final String label;
  final GayaKategori gaya;

  @override
  Widget build(BuildContext context) => Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(color: gaya.bg, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: gaya.dot,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xB3FFFFFF), width: 2, strokeAlign: BorderSide.strokeAlignOutside),
            ),
          ),
          const SizedBox(width: 6),
          Text(label, maxLines: 1, style: ts(12, w700, color: gaya.fg)),
        ]),
      );
}

/// .chip
class InfoChip extends StatelessWidget {
  const InfoChip(this.icon, this.label, {super.key, this.iconSize = 14, this.weight = w600, this.padX = 10});
  final Ic icon;
  final String label;
  final double iconSize, padX;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) => Container(
        height: 28,
        padding: EdgeInsets.symmetric(horizontal: padX),
        decoration: BoxDecoration(
          color: K.surfaceAlt,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: K.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AppIcon(icon, size: iconSize, color: K.text2),
          const SizedBox(width: 6),
          Text(label, style: ts(12, weight, color: K.text2)),
        ]),
      );
}

/// .value-row: angka besar + satuan, sejajar baseline.
class ValueRow extends StatelessWidget {
  const ValueRow(this.value, this.unit, {super.key, required this.style, this.gap = 6, this.unitStyle});
  final String value, unit;
  final TextStyle style;
  final TextStyle? unitStyle;
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(value, style: style),
          SizedBox(width: gap),
          Text(unit, style: unitStyle ?? ts(13, w600, color: K.text2)),
        ],
      );
}

/// .card-title
class CardTitle extends StatelessWidget {
  const CardTitle(this.text, {super.key, this.leading, this.fit = false});
  final String text;
  final Widget? leading;

  /// Kecilkan sedikit bila tidak muat (bukan dipotong "...").
  final bool fit;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        if (leading != null) ...[leading!, const SizedBox(width: 10)],
        Flexible(
          child: fit
              ? FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(text, maxLines: 1, style: ts(14.5, w700)))
              : Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(14.5, w700)),
        ),
      ]);
}

/// .btn.btn-primary / .btn.disabled
class GradButton extends StatelessWidget {
  const GradButton({super.key, required this.label, required this.onTap, this.enabled = true});
  final String label;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final on = enabled && onTap != null;
    return Semantics(
      button: true,
      enabled: on,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 54,
        decoration: BoxDecoration(
          gradient: on ? K.btnGrad : null,
          color: on ? null : const Color(0xFFE4E8EE),
          borderRadius: BorderRadius.circular(18),
          boxShadow: on ? K.shadowBtn : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: on ? onTap : null,
            child: Center(
              child: Text(label, style: ts(15.5, w700, color: on ? Colors.white : const Color(0xFF9AA5B4))),
            ),
          ),
        ),
      ),
    );
  }
}

/// Info kecil "aplikasi untuk latihan".
class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(padding: EdgeInsets.only(top: 1), child: AppIcon(Ic.info, size: 16, color: K.text2)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Aplikasi ini untuk latihan, bukan alat diagnosis. Konsultasikan hasil dengan tenaga kesehatan.',
              style: ts(12, w500, color: K.text2, height: 1.4),
            ),
          ),
        ]),
      );
}

/// .form-top: gradien tipis di atas layar tanpa header.
class FormTop extends StatelessWidget {
  const FormTop({super.key});

  @override
  Widget build(BuildContext context) => const Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: 150,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFDDF1F2), Color(0x00DDF1F2)],
              ),
            ),
          ),
        ),
      );
}

/// Lingkaran dekorasi transparan di header gradien.
class Deco extends StatelessWidget {
  const Deco({super.key, required this.size, this.opacity = 0.08});
  final double size, opacity;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: opacity)),
      );
}

/// Judul halaman tab (.appbar.pad h1).
class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Align(alignment: Alignment.centerLeft, child: Text(text, style: ts(20, w800, ls: -0.4))),
        ),
      );
}

/// Kartu kosong (belum ada data).
class EmptyCard extends StatelessWidget {
  const EmptyCard({super.key, required this.icon, required this.title, required this.subtitle, this.fg = K.primary, this.bg = K.primarySoft});
  final Ic icon;
  final String title, subtitle;
  final Color fg, bg;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Column(children: [
          Circ(icon, fg: fg, bg: bg, size: 52, iconSize: 24),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: ts(15, w800)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center, style: ts(12.5, w500, color: K.text2, height: 1.45)),
        ]),
      );
}

/// Lapisan status bar: ikon terang/gelap sesuai latar.
class StatusStyle extends StatelessWidget {
  const StatusStyle({super.key, required this.light, required this.child});
  final bool light;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: (light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: child,
      );
}
