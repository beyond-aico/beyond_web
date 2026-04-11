// lib/src/pages/services_page.dart
import 'package:flutter/material.dart';
import '../utils/app_constants.dart'; // ✅ استيراد الثوابت

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  // حذفنا التعريفات المحلية للألوان لأننا سنستخدم AppColors

  bool _isArabic(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = _isArabic(context);

    // ---- نصوص ثنائية اللغة (مؤقتًا) ----
    final title = isAr ? 'الخدمات' : 'Services';
    final subtitle = isAr
        ? 'نصمّم ونطوّر تطبيقات ومواقع، ونقدّم حلول ذكاء اصطناعي مدمجة.'
        : 'We design & develop apps and websites, and deliver embedded AI solutions.';
    final sections = _sectionsData(isAr);

    return Scaffold(
      backgroundColor: AppColors.offWhite, // ✅ استخدام الثوابت
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ===== Hero Section =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  bottom: BorderSide(color: Color(0x11000000), width: 1),
                ),
                image: DecorationImage(
                  image: const AssetImage(AppAssets.heroBackground), // ✅ استخدام الثوابت
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.white.withOpacity(0.95), // تحسين رؤية النصوص فوق الخلفية
                    BlendMode.srcATop,
                  ),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: t.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textBlack,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: t.titleMedium?.copyWith(
                          color: AppColors.darkGray.withOpacity(0.85),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 36),

            // ===== Grid of Service Cards =====
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      int cross = 3;
                      if (width < 1100) cross = 2;
                      if (width < 700) cross = 1;
                      
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: sections.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cross,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          // ✅ تم تحسين الـ Ratio لمنع الـ Overflow في الشاشات المختلفة
                          childAspectRatio: width < 700 ? 0.9 : (width < 1100 ? 1.05 : 1.15),
                        ),
                        itemBuilder: (context, index) {
                          final s = sections[index];
                          return _ServiceCard(
                            icon: s.icon,
                            title: s.title,
                            bullets: s.bullets,
                            ctaText: s.cta,
                            onTap: s.onTap,
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 48),

            // ===== CTA Section =====
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    children: [
                      Text(
                        isAr ? 'جاهز تبني منتجك بالذكاء الاصطناعي؟' : 'Ready to build your AI-powered product?',
                        textAlign: TextAlign.center,
                        style: t.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGray,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () => Navigator.pushNamed(context, '/contact'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.darkGray,
                              foregroundColor: AppColors.offWhite,
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            ),
                            child: Text(isAr ? 'تواصل معنا' : 'Contact Us'),
                          ),
                          OutlinedButton(
                            onPressed: () => Navigator.pushNamed(context, '/developers'),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.darkGray),
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            ),
                            child: Text(isAr ? 'واجهة المطورين' : 'Developers API'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  List<_SectionData> _sectionsData(bool isAr) {
    return [
      _SectionData(
        icon: Icons.widgets_outlined,
        title: isAr ? 'تطوير برمجيات مخصّصة' : 'Software Development',
        bullets: isAr
            ? [
                'تطبيقات ويب وموبايل (Flutter) بهندسة قابلة للتوسّع',
                'واجهات حديثة وتجربة استخدام نظيفة',
                'تكامل مع الأنظمة القائمة (ERP/CRM/APIs)',
              ]
            : [
                'Scalable Web & Mobile apps using Flutter.',
                'Modern UI and clean user experiences.',
                'Full integration with existing ERP/CRM systems.',
              ],
        cta: isAr ? 'شاهد مشاريعنا' : 'View Projects',
        onTap: (ctx) => Navigator.pushNamed(ctx, '/projects'),
      ),
      _SectionData(
        icon: Icons.smart_toy_outlined,
        title: isAr ? 'حلول المساعد الذكي' : 'Beyond Assistant',
        bullets: isAr
            ? [
                'مساعد ذكي مدمج يفهم نية المستخدم',
                'تحسين معدلات التحويل والاحتفاظ بالعملاء',
                'دعم فني وتوجيه ذكي داخل التطبيق 24/7',
              ]
            : [
                'In-app AI that understands user intent.',
                'Boost conversion and customer retention.',
                '24/7 intelligent guidance and support.',
              ],
        cta: isAr ? 'صفحة المطورين' : 'Go to Developers',
        onTap: (ctx) => Navigator.pushNamed(ctx, '/developers'),
      ),
      _SectionData(
        icon: Icons.record_voice_over_outlined,
        title: isAr ? 'الصوت واللغة (AR-EG)' : 'Voice & Language',
        bullets: isAr
            ? [
                'تحويل الكلام لنص وصوت باللهجة المصرية',
                'تجارب صوتية واقعية وسريعة جداً',
                'تنفيذ سحابي أو محلي لضمان الخصوصية',
              ]
            : [
                'Egyptian Arabic STT and TTS solutions.',
                'Ultra-fast, realistic voice experiences.',
                'Cloud or Edge deployment options.',
              ],
        cta: isAr ? 'تواصل للتفاصيل' : 'Contact for details',
        onTap: (ctx) => Navigator.pushNamed(ctx, '/contact'),
      ),
    ];
  }
}

// ===== Card Widget (إصلاح الـ Overflow الجذري) =====
class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> bullets;
  final String ctaText;
  final void Function(BuildContext) onTap;

  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.bullets,
    required this.ctaText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.darkGray.withOpacity(0.05)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onTap(context),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: AppColors.darkGray),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 12),
              // ✅ الحل: وضع القائمة داخل Expanded و ListView لمنع الـ Overflow
              Expanded(
                child: ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  children: bullets.map((b) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 16, color: AppColors.darkGray),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            b,
                            style: t.bodyMedium?.copyWith(height: 1.4, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ctaText,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGray,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== Model =====
class _SectionData {
  final IconData icon;
  final String title;
  final List<String> bullets;
  final String cta;
  final void Function(BuildContext) onTap;

  _SectionData({
    required this.icon,
    required this.title,
    required this.bullets,
    required this.cta,
    required this.onTap,
  });
}