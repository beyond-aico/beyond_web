import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

/// ShowcaseSlider
/// - دائري/نظيف لعرض لوجوهات العملاء
/// - Responsive: يظبط viewportFraction حسب العرض
/// - AutoPlay + يوقف على الـ hover (Web)
/// - يقبل لوجوهات من الـ assets أو Network
///
/// Usage:
///   ShowcaseSlider(
///     logos: const [
///       'assets/images/logos/waffarha.png',
///       'assets/images/logos/rabbit.png',
///       'assets/images/logos/kanz.png',
///       'assets/images/logos/btech.png',
///       'assets/images/logos/elmenus.png',
///       'assets/images/logos/bazooka.png',
///     ],
///     useGrayscaleOnIdle: false, // الألوان الطبيعية
///     onTapLogo: (index, path) { /* optional */ },
///   ),
class ShowcaseSlider extends StatefulWidget {
  final List<String> logos;
  final void Function(int index, String path)? onTapLogo;
  final double itemDiameter; // القطر الخارجي للدائرة
  final EdgeInsets itemPadding;
  final bool useGrayscaleOnIdle;

  const ShowcaseSlider({
    super.key,
    required this.logos,
    this.onTapLogo,
    this.itemDiameter = 100,
    this.itemPadding = const EdgeInsets.all(12),
    this.useGrayscaleOnIdle = false,
  });

  @override
  State<ShowcaseSlider> createState() => _ShowcaseSliderState();
}

class _ShowcaseSliderState extends State<ShowcaseSlider> {
  bool _pause = false;

  double _viewportFractionForWidth(double w) {
    if (w < 380) return 0.60;
    if (w < 640) return 0.42;
    if (w < 900) return 0.30;
    return 0.22;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = Directionality.of(context) == TextDirection.rtl;

    return Column(
      children: [
        Text(
          isAr ? 'مشاريعنا ' : 'Our Projects',
          textAlign: TextAlign.center,
          style: t.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, constraints) {
            final vf = _viewportFractionForWidth(constraints.maxWidth);
            return MouseRegion(
              onEnter: (_) {
                if (kIsWeb) setState(() => _pause = true);
              },
              onExit: (_) {
                if (kIsWeb) setState(() => _pause = false);
              },
              child: CarouselSlider(
                options: CarouselOptions(
                  autoPlay: !_pause,
                  autoPlayInterval: const Duration(seconds: 2),
                  enableInfiniteScroll: true,
                  enlargeCenterPage: false,
                  viewportFraction: vf,
                  height: widget.itemDiameter + 20,
                ),
                items: List.generate(widget.logos.length, (i) {
                  final path = widget.logos[i];
                  return Center(
                    child: _LogoBubble(
                      diameter: widget.itemDiameter,
                      padding: widget.itemPadding,
                      imagePath: path,
                      grayscale: widget.useGrayscaleOnIdle,
                      onTap: () => widget.onTapLogo?.call(i, path),
                    ),
                  );
                }),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _LogoBubble extends StatefulWidget {
  final double diameter;
  final EdgeInsets padding;
  final String imagePath;
  final bool grayscale;
  final VoidCallback? onTap;

  const _LogoBubble({
    required this.diameter,
    required this.padding,
    required this.imagePath,
    required this.grayscale,
    this.onTap,
  });

  @override
  State<_LogoBubble> createState() => _LogoBubbleState();
}

class _LogoBubbleState extends State<_LogoBubble> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final childImage = _buildImage(widget.imagePath, fit: BoxFit.contain);

    // لو grayscale مفعّل ومش Hover، نطبّق الفلتر؛ غير كده نعرض الصورة طبيعي
    final imageWidget = (widget.grayscale && !_hover)
        ? ColorFiltered(
            colorFilter: const ColorFilter.matrix(<double>[
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0,      0,      0,      1, 0,
            ]),
            child: childImage,
          )
        : childImage;

    final bubble = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      width: _hover ? widget.diameter + 4 : widget.diameter,
      height: _hover ? widget.diameter + 4 : widget.diameter,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      // مهم: القص داخل الدائرة لمنع أي خروج للصورة
      child: ClipOval(
        child: Padding(
          padding: widget.padding,
          child: imageWidget,
        ),
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(onTap: widget.onTap, child: bubble),
    );
  }

  Widget _buildImage(String path, {BoxFit fit = BoxFit.contain}) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(path, fit: fit);
    }
    return Image.asset(path, fit: fit);
  }
}
