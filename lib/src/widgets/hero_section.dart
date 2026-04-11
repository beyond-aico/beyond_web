import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // ✅ إضافة الاستيراد
import '../utils/app_constants.dart';


class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // هوية الألوان
  static const Color kDarkGray = Color(0xFF1F1F1F);
  static const Color kTextBlack = Colors.black;

  @override
  void initState() {
    super.initState();
_controller = AnimationController(
  vsync: this,
  duration: const Duration(seconds: 26), // كانت 20
)..repeat();

  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isArabic => Directionality.of(context) == TextDirection.rtl;

  // ===== Helpers: responsive sizes by width =====
  double _sizeByWidth(BuildContext context,
      {required double xs, required double md, required double xl}) {
    final w = MediaQuery.of(context).size.width;
    if (w < 600) return xs;      // mobile
    if (w < 1100) return md;     // tablet / small laptop
    return xl;                    // desktop
  }

  EdgeInsets _pagePadding(BuildContext context) {
    final h = _sizeByWidth(context, xs: 14, md: 20, xl: 24);
    return EdgeInsets.symmetric(horizontal: h);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final mq = MediaQuery.of(context);
    final isNarrow = mq.size.width < 900;

final isAr = _isArabic;
    final headline = _isArabic
        ? 'نصمّم ونطوّر تطبيقات ومواقع\nونقدّم حلول ذكاء اصطناعي مدمجة'
        : 'We design & develop apps and websites\nwith embedded AI solutions';
    final slogan = _isArabic ? 'Where ideas go real' : 'Where ideas go real';
    final sub = _isArabic
        ? 'مساعد داخل الواجهة يفتح الأقسام، يضيف للسلة، ويجاوب المستخدم\n— تجربة ذكية تقود المبيعات وتقلّل التسرّب.'
        : 'An in-app assistant that opens sections, adds to cart,\nanswers users — driving sales and reducing drop-offs.';

    // أحجام مرنة
    final heroHeight = _sizeByWidth(context, xs: 520, md: 580, xl: 620);
    final headlineFont = _sizeByWidth(context, xs: 28, md: 36, xl: 48);
    final subFont = _sizeByWidth(context, xs: 14, md: 16, xl: 18);
    final chipPaddingH = _sizeByWidth(context, xs: 10, md: 12, xl: 14);
    final chipRadius = _sizeByWidth(context, xs: 10, md: 12, xl: 14);
    final buttonHPad = _sizeByWidth(context, xs: 18, md: 20, xl: 22);
    final buttonVPad = _sizeByWidth(context, xs: 12, md: 13, xl: 14);
    _sizeByWidth(context, xs: 12, md: 14, xl: 16);
    final iconSize = _sizeByWidth(context, xs: 16, md: 18, xl: 18);
    final maxTextWidth = _sizeByWidth(context, xs: 520, md: 640, xl: 680);

    return SizedBox(
      height: heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ===== Animated Background =====
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _BlobsPainter(progress: _controller.value),
              );
            },
          ),

          // ===== Content =====
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: _pagePadding(context),
                child: _Entrance(
                  delayMs: 0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: isNarrow
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      // Headline
                      _Entrance(
                        delayMs: 50,
                        child: Text(
                          headline,
                          textAlign:
                              isNarrow ? TextAlign.center : TextAlign.start,
                          style: (t.displaySmall ?? t.headlineLarge)?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            color: kTextBlack,
                            fontSize: headlineFont,
                          ),
                        ),
                      ),
                      SizedBox(height: _sizeByWidth(context, xs: 12, md: 14, xl: 16)),

                      // Slogan chip (زجاجي/خفيف)
                     // Slogan chip (زجاجي/خفيف) + onTap -> /about
_Entrance(
  delayMs: 150,
  child: MouseRegion(
    cursor: SystemMouseCursors.click,
    child: InkWell(
      onTap: () => Navigator.pushNamed(context, '/about'),
      borderRadius: BorderRadius.circular(chipRadius),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: chipPaddingH, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.55),
          borderRadius: BorderRadius.circular(chipRadius),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_outlined, size: iconSize),
            const SizedBox(width: 8),
            Text(
              slogan,
              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  ),
),


                      SizedBox(height: _sizeByWidth(context, xs: 10, md: 12, xl: 14)),

                      // Sub text
                      _Entrance(
                        delayMs: 250,
                        child: SizedBox(
                          width: isNarrow ? double.infinity : maxTextWidth,
                          child: Text(
                            sub,
                            textAlign:
                                isNarrow ? TextAlign.center : TextAlign.start,
                            style: t.titleMedium?.copyWith(
                              height: 1.6,
                              color: kDarkGray.withOpacity(0.9),
                              fontSize: subFont,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: _sizeByWidth(context, xs: 18, md: 22, xl: 24)),

                      // CTAs
                      _Entrance(
                        delayMs: 350,
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: isNarrow
                              ? WrapAlignment.center
                              : WrapAlignment.start,
                          children: [
                          ElevatedButton(
  onPressed: () => context.go('/services'), // ✅ تعديل المسار
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.darkGray,
    foregroundColor: AppColors.offWhite,
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  child: Text(isAr ? 'خدماتنا' : 'Our Services'),
),
const SizedBox(width: 16),
OutlinedButton(
  onPressed: () => context.go('/contact'), // ✅ تعديل المسار
  style: OutlinedButton.styleFrom(
    side: const BorderSide(color: AppColors.darkGray, width: 1.5),
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  child: Text(isAr ? 'تواصل معنا' : 'Contact Us'),
),
                            TextButton.icon(
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/developers'),
                              icon:
                                  Icon(Icons.smart_toy_outlined, size: iconSize),
                              style: TextButton.styleFrom(
                                foregroundColor: kTextBlack,
                                padding: EdgeInsets.symmetric(
                                    horizontal: buttonHPad * 0.9,
                                    vertical: buttonVPad * 0.85),
                              ),
                              label: Text(_isArabic
                                  ? 'واجهة المساعد للمطورين'
                                  : 'Assistant API for Devs'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Painter للخلفية المتحركة (Blobs رشيقة بدون تسطير)
class _BlobsPainter extends CustomPainter {
  final double progress; // 0..1 from controller
  _BlobsPainter({required this.progress});

  // ألوان الهوية (تدرّجات ناعمة)
  final Color c1 = const Color(0xFF1F1F1F); // dark gray
  final Color c2 = const Color(0xFF000000); // black
  final Color c3 = const Color(0xFFF3F3F3); // off white

  @override
  void paint(Canvas canvas, Size size) {
    // خلفية فاتحة جدًّا
    final bg = Paint()..color = const Color(0xFFFAFAFA);
    canvas.drawRect(Offset.zero & size, bg);

    // حسبة حركة بسيطة Sin/Cos
    double t(double base, double amp, double speed, double phase) {
      return base + math.sin((progress * 2 * math.pi * speed) + phase) * amp;
    }

    // Blob 1 — يمين أعلى
    _drawBlob(
      canvas,
      size,
      center: Offset(
        t(size.width * 0.78, 40, 1.0, 0),
        t(size.height * 0.22, 30, 1.2, 1.0),
      ),
      baseRadius: size.shortestSide * 0.22,
      colors: [
        c2.withOpacity(0.15),
        c1.withOpacity(0.06),
        c3.withOpacity(0.0),
      ],
    );

    // Blob 2 — يسار وسط
    _drawBlob(
      canvas,
      size,
      center: Offset(
        t(size.width * 0.22, 36, 1.1, 2.0),
        t(size.height * 0.54, 28, 0.9, 0.5),
      ),
      baseRadius: size.shortestSide * 0.26,
      colors: [
        c1.withOpacity(0.12),
        c2.withOpacity(0.05),
        c3.withOpacity(0.0),
      ],
    );

    // Blob 3 — أسفل يمين
    _drawBlob(
      canvas,
      size,
      center: Offset(
        t(size.width * 0.62, 30, 0.8, 1.7),
        t(size.height * 0.80, 24, 1.3, 2.4),
      ),
      baseRadius: size.shortestSide * 0.18,
      colors: [
        c2.withOpacity(0.10),
        c1.withOpacity(0.05),
        c3.withOpacity(0.0),
      ],
    );
  }

  void _drawBlob(
    Canvas canvas,
    Size size, {
    required Offset center,
    required double baseRadius,
    required List<Color> colors,
  }) {
    final rect = Rect.fromCircle(center: center, radius: baseRadius);
    final grad = RadialGradient(
      colors: colors,
      stops: const [0.0, 0.6, 1.0],
    );
    final paint = Paint()..shader = grad.createShader(rect);
    canvas.drawCircle(center, baseRadius, paint);
  }

  @override
  bool shouldRepaint(covariant _BlobsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// حركة دخول أنيقة (Fade + slight slide) مع تأخير اختياري
class _Entrance extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const _Entrance({required this.child, required this.delayMs});

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        offset: _visible ? Offset.zero : const Offset(0, 0.08),
        child: widget.child,
      ),
    );
  }
}
