import 'dart:math' as math;

import 'package:flutter/material.dart';

/// هوية "دفتر": شكل التطبيق كله بيطلع من هنا، ومفيش شاشة بتحدد ألوان أو أشكال بنفسها.
///
/// - **حبر وورق:** أزرق MTI غامق زي الحبر على خلفية ورق دافية (مش رمادي ولا أبيض ناصع).
/// - **الختم:** برتقالي MTI للأفعال المهمة والتنبيه، زي ختم الكلية على الورق.
/// - **الركن المقصوص:** الكروت والأزرار والحقول ركنها اللي في أول السطر من فوق، واللي في آخره من تحت،
///   مقصوصين بزاوية (زي بطاقة أو ختم)، والركنين التانيين حادين. مفيش زوايا دائرية في أي مكان.
/// - **الخاتم:** نجمة ثمانية من الزخرفة الإسلامية، كنقشة خفيفة في الشريط الجانبي وشاشة الدخول.
/// - **سطور الدفتر:** خطوط رفيعة دافية بدل الظلال، وخط ملون في أول الكارت للحالة.
/// - **الأرقام والأكواد:** بخط IBM Plex Mono بأرقام متساوية العرض، زي الكشوف.
@immutable
class BrandPalette extends ThemeExtension<BrandPalette> {
  const BrandPalette({
    required this.ink,
    required this.inkDeep,
    required this.onInk,
    required this.paper,
    required this.paperRaised,
    required this.paperSunken,
    required this.hairline,
    required this.seal,
    required this.onSeal,
    required this.sealText,
    required this.muted,
    required this.patternOpacity,
  });

  /// الحبر: النصوص المهمة والأزرار الأساسية.
  final Color ink;

  /// الحبر الغامق: الشريط الجانبي ورأس شاشة الدخول.
  final Color inkDeep;

  /// النص فوق [inkDeep].
  final Color onInk;

  /// الورق: خلفية الشاشات.
  final Color paper;

  /// ورقة فوق الورق: الكروت والحوارات.
  final Color paperRaised;

  /// الورق الغاطس: الحقول وخلفيات الأقسام.
  final Color paperSunken;

  /// سطور الدفتر: الحدود والفواصل.
  final Color hairline;

  /// الختم: برتقالي MTI.
  final Color seal;
  final Color onSeal;

  /// الختم كلون نص صغير (أغمق شوية عشان يتقري على الورق).
  final Color sealText;

  /// النص الثانوي.
  final Color muted;

  /// شفافية نقشة الخاتم.
  final double patternOpacity;

  static const light = BrandPalette(
    ink: Color(0xFF1B3A6B),
    inkDeep: Color(0xFF10264A),
    onInk: Color(0xFFF4EEDF),
    paper: Color(0xFFF5F0E4),
    paperRaised: Color(0xFFFFFCF4),
    paperSunken: Color(0xFFEDE6D6),
    hairline: Color(0xFFD9CEB6),
    seal: Color(0xFFE0701A),
    onSeal: Color(0xFFFFFFFF),
    sealText: Color(0xFFA94E08),
    muted: Color(0xFF6B6352),
    patternOpacity: 0.08,
  );

  static const dark = BrandPalette(
    ink: Color(0xFF9DB8EE),
    inkDeep: Color(0xFF0A1325),
    onInk: Color(0xFFEDE5D2),
    paper: Color(0xFF111A2B),
    paperRaised: Color(0xFF182338),
    paperSunken: Color(0xFF0D1522),
    hairline: Color(0xFF2C3A55),
    seal: Color(0xFFFF9442),
    onSeal: Color(0xFF2A1300),
    sealText: Color(0xFFFFB273),
    muted: Color(0xFFADA491),
    patternOpacity: 0.07,
  );

  @override
  BrandPalette copyWith({
    Color? ink,
    Color? inkDeep,
    Color? onInk,
    Color? paper,
    Color? paperRaised,
    Color? paperSunken,
    Color? hairline,
    Color? seal,
    Color? onSeal,
    Color? sealText,
    Color? muted,
    double? patternOpacity,
  }) => BrandPalette(
    ink: ink ?? this.ink,
    inkDeep: inkDeep ?? this.inkDeep,
    onInk: onInk ?? this.onInk,
    paper: paper ?? this.paper,
    paperRaised: paperRaised ?? this.paperRaised,
    paperSunken: paperSunken ?? this.paperSunken,
    hairline: hairline ?? this.hairline,
    seal: seal ?? this.seal,
    onSeal: onSeal ?? this.onSeal,
    sealText: sealText ?? this.sealText,
    muted: muted ?? this.muted,
    patternOpacity: patternOpacity ?? this.patternOpacity,
  );

  @override
  BrandPalette lerp(BrandPalette? other, double t) {
    if (other == null) return this;
    return BrandPalette(
      ink: Color.lerp(ink, other.ink, t)!,
      inkDeep: Color.lerp(inkDeep, other.inkDeep, t)!,
      onInk: Color.lerp(onInk, other.onInk, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      paperRaised: Color.lerp(paperRaised, other.paperRaised, t)!,
      paperSunken: Color.lerp(paperSunken, other.paperSunken, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      seal: Color.lerp(seal, other.seal, t)!,
      onSeal: Color.lerp(onSeal, other.onSeal, t)!,
      sealText: Color.lerp(sealText, other.sealText, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      patternOpacity:
          patternOpacity + (other.patternOpacity - patternOpacity) * t,
    );
  }
}

extension BrandContext on BuildContext {
  /// ألوان الهوية للثيم الحالي (نهاري أو ليلي).
  BrandPalette get brand =>
      Theme.of(this).extension<BrandPalette>() ?? BrandPalette.light;
}

/// أشكال الهوية ومقاساتها. أي شكل في التطبيق بيتاخد من هنا.
abstract final class Brand {
  static const fontFamily = 'IBM Plex Sans Arabic';
  static const monoFontFamily = 'IBM Plex Mono';

  /// مقاسات القصة: للحوارات والكروت الكبيرة، للكروت والأزرار والحقول، وللـ badges الصغيرة.
  static const cutLarge = 16.0;
  static const cut = 10.0;
  static const cutSmall = 5.0;

  /// مسافات ثابتة (مضاعفات 4).
  static const space1 = 4.0;
  static const space2 = 8.0;
  static const space3 = 12.0;
  static const space4 = 16.0;
  static const space5 = 20.0;
  static const space6 = 24.0;
  static const space8 = 32.0;

  /// سمك خط الحالة في أول الكارت.
  static const ruleWidth = 4.0;

  static const motion = Duration(milliseconds: 220);

  /// الركن المقصوص: أول السطر من فوق وآخره من تحت (بيتعكس مع RTL).
  static OutlinedBorder shape({
    double size = cut,
    BorderSide side = BorderSide.none,
  }) => BeveledRectangleBorder(
    side: side,
    borderRadius: BorderRadiusDirectional.only(
      topStart: Radius.circular(size),
      bottomEnd: Radius.circular(size),
    ),
  );

  /// الأربع أركان مقصوصين (للمؤشرات الصغيرة والأفاتار).
  static OutlinedBorder facet({
    double size = cutSmall,
    BorderSide side = BorderSide.none,
  }) => BeveledRectangleBorder(
    side: side,
    borderRadius: BorderRadius.circular(size),
  );

  /// خلفية ورقة بالركن المقصوص وحد رفيع (بدل `BoxDecoration` + `borderRadius`).
  static ShapeDecoration panel(
    BuildContext context, {
    Color? color,
    Color? border,
    double size = cut,
    double borderWidth = 1,
  }) {
    final brand = context.brand;
    return ShapeDecoration(
      color: color ?? brand.paperRaised,
      shape: shape(
        size: size,
        side: border == null && borderWidth == 0
            ? BorderSide.none
            : BorderSide(color: border ?? brand.hairline, width: borderWidth),
      ),
    );
  }

  /// خلفية ملونة خفيفة بلون معين (حالة، دور) بنفس الشكل.
  static ShapeDecoration tint(
    Color color, {
    double size = cut,
    double alpha = 0.10,
    bool outlined = true,
  }) => ShapeDecoration(
    color: color.withValues(alpha: alpha),
    shape: shape(
      size: size,
      side: outlined
          ? BorderSide(color: color.withValues(alpha: 0.45))
          : BorderSide.none,
    ),
  );

  /// الأرقام بخط الكشوف (أرقام متساوية العرض).
  static TextStyle numeric(TextStyle? base) =>
      (base ?? const TextStyle()).copyWith(
        fontFamily: monoFontFamily,
        fontFeatures: const [FontFeature.tabularFigures()],
        letterSpacing: 0,
      );

  /// كود المادة: mono صغير.
  static TextStyle code(
    BuildContext context, {
    Color? color,
    double size = 12,
  }) => TextStyle(
    fontFamily: monoFontFamily,
    fontSize: size,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: color ?? context.brand.muted,
  );
}

/// نقشة الخاتم (نجمة ثمانية: مربعين متراكبين بزاوية 45°) على شبكة، بخط رفيع.
class KhatamPattern extends CustomPainter {
  const KhatamPattern({required this.color, this.cell = 44, this.stroke = 1});

  final Color color;
  final double cell;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final r = cell * 0.30;
    final star = Path();
    for (final rotation in const [0.0, math.pi / 4]) {
      for (var i = 0; i < 4; i++) {
        final a = rotation + math.pi / 4 + i * math.pi / 2;
        final p = Offset(math.cos(a) * r, math.sin(a) * r);
        i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
      }
      star.close();
    }
    for (var y = 0.0; y < size.height + cell; y += cell) {
      final shift = ((y / cell).round().isOdd) ? cell / 2 : 0.0;
      for (var x = -cell; x < size.width + cell; x += cell) {
        canvas.save();
        canvas.translate(x + shift, y);
        canvas.drawPath(star, paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(KhatamPattern old) =>
      old.color != color || old.cell != cell || old.stroke != stroke;
}

/// علامة الجامعة (MTI): اللوجو على لوح فاتح بالركن المقصوص، فبيبان على الشريط الغامق وفي الوضع الليلي.
/// [size] ارتفاع اللوح، وعرضه على قد اللوجو.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36, this.full = false});

  /// اللوجو كامل باسم الجامعة (شاشة الدخول)، بدل حروف MTI بس.
  const BrandMark.full({super.key, this.size = 96}) : full = true;

  final double size;
  final bool full;

  static const markAsset = 'assets/images/mti-mark.png';
  static const logoAsset = 'assets/images/mti-logo-light-roboto.png';

  @override
  Widget build(BuildContext context) {
    final pad = size * (full ? 0.1 : 0.14);
    // نسبة العرض للارتفاع في الصورتين
    final ratio = full ? 271 / 155 : 159 / 99;
    final inner = size - pad * 2;
    return Semantics(
      label: 'MTI',
      image: true,
      child: Container(
        width: inner * ratio + pad * 2.4,
        height: size,
        padding: EdgeInsets.symmetric(horizontal: pad * 1.2, vertical: pad),
        decoration: ShapeDecoration(
          color: BrandPalette.light.paperRaised,
          shape: Brand.shape(size: size * (full ? 0.14 : 0.24)),
        ),
        child: Image.asset(
          full ? logoAsset : markAsset,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

/// عنوان قسم: سطر صغير بلون الختم فوق العنوان (زي رؤوس الكشوف).
class BrandSectionTitle extends StatelessWidget {
  const BrandSectionTitle(this.title, {super.key, this.kicker, this.trailing});

  final String title;
  final String? kicker;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 3,
          height: kicker == null ? 20 : 34,
          color: context.brand.seal,
        ),
        const SizedBox(width: Brand.space2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (kicker != null)
                Text(
                  kicker!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: context.brand.sealText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(title, style: theme.textTheme.titleMedium),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
