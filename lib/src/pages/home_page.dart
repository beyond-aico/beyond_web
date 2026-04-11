import 'package:beyond_ai/src/widgets/showcase_slider.dart';
import 'package:flutter/material.dart';
import '../widgets/hero_section.dart';
import '../widgets/services_preview.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Color kOffWhite = Color(0xFFF3F3F3);
  static const Color kDarkGray = Color(0xFF1F1F1F);
  static const Color kTextBlack = Colors.black;

  final List<String> _logos = const [
    'assets/images/elgarage.png',
    'assets/images/boghdady.png',
    'assets/images/smartvestment.png',


  ];

  bool _isArabic(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = _isArabic(context);

    return Scaffold(
      backgroundColor: kOffWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const HeroSection(),

            const SizedBox(height: 64),
            ShowcaseSlider(
            logos: _logos,
             useGrayscaleOnIdle: false,
             onTapLogo: (index, path) {
            },
           ),

            const SizedBox(height: 80),

            // 🔹 Services Preview (ملخّص الخدمات الثلاثة)
            const ServicesPreview(),

            const SizedBox(height: 80),

            // 🔹 CTA Section (دعوة للإجراء)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
              color: Colors.white,
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    isAr
                        ? 'جاهز تبني تطبيقك المدعوم بالذكاء الاصطناعي؟'
                        : 'Ready to build your AI-powered app?',
                    textAlign: TextAlign.center,
                    style: t.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kDarkGray,
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/contact');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kDarkGray,
                          foregroundColor: kOffWhite,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(isAr ? 'ابدأ الآن' : 'Get Started'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
