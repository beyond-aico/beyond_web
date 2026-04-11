import 'package:beyond_ai/src/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
/// ServicesPreview
/// - Grid ريسبونسف 3 كروت بتعكس خدمات Beyond AI
/// - ألوان الهوية (أوف وايت/أسود/رمادي)
/// - CTA لكل كرت
///
/// Usage:
///   const ServicesPreview(),
class ServicesPreview extends StatelessWidget {
  const ServicesPreview({super.key});

  static const Color kOffWhite = Color(0xFFF3F3F3);
  static const Color kDarkGray = Color(0xFF1F1F1F);
  static const Color kTextBlack = Colors.black;

  bool _isAr(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = _isAr(context);

    final title = isAr ? 'حلولنا' : 'Our Solutions';
    final subtitle = isAr
        ? ''
        : '';

    final items = _items(isAr);

    return Container(
      color: kOffWhite,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: t.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: kTextBlack,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(
                  color: Colors.black87,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 28),

              // Grid responsive
              LayoutBuilder(builder: (context, c) {
                final w = c.maxWidth;
                int cross = 3;
                if (w < 980) cross = 2;
                if (w < 640) cross = 1;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cross,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final it = items[i];
                    return _ServiceCard(
                      icon: it.icon,
                      title: it.title,
                      desc: it.desc,
                      cta: it.cta,
                      onTap: it.onTap,
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  List<_ServiceItem> _items(bool isAr) => [
        _ServiceItem(
          icon: Icons.smart_toy_outlined,
          title: isAr ? 'مساعد ذكي عبر API' : 'Beyond Assistant',
          desc: isAr
              ? 'أضف لمسةً من الذكاء إلى أزرارك، بل وأكثر. لأن منتجك يستحق أكثر من مجرد أزرار، فهو يستحق لمسةً من الذكاء.'
              : 'Add brains to your buttons — and beyond. Because your product deserves more than just buttons — it deserves brains.',
          cta: isAr ? 'ابدأ الدمج' : 'Start integrating',
          onTap: (ctx) => ctx.go('/developers'),
        ),
        _ServiceItem(
          icon: Icons.devices_other_outlined,
          title: isAr ? 'تطوير تطبيقات ومواقع' : 'Apps & Websites',
          desc: isAr
              ? 'حوّل أفكارك إلى تجارب رقمية سلسة. لأن رؤيتك تستحق أكثر من مجرد برمجة، بل تستحق التأثير.'
              : 'Turn your ideas into seamless digital experiences. Because your vision deserves more than code — it deserves impact.',
          cta: isAr ? 'شاهد الخدمات' : 'View services',
          onTap: (ctx) => ctx.go('/services'),
        ),
        _ServiceItem(
          icon: Icons.auto_awesome_mosaic_outlined,
          title: isAr ? 'نماذج الذكاء الاصطناعي المُخصصة' : 'Tailored AI Models',
          desc: isAr
              ? 'ذكاء اصطناعي يناسب احتياجاتك تمامًا، لأنه كذلك. نحسّن نماذجنا الحالية أو نصمم نماذج جديدة مصممة خصيصًا لبياناتك، لنقدم لك نتائج شخصية ودقيقة وفعالة.'
              : 'AI that fits like it was built for you — because it is. We fine-tune existing models or craft new ones trained on your data to deliver results that feel personal, precise, and powerful.',
          cta: isAr ? 'تواصل معنا' : 'Contact us',
          onTap: (ctx) => ctx.go('/contact'),
        ),
      ];
}

// ======= internal models/widgets =======

class _ServiceItem {
  final IconData icon;
  final String title;
  final String desc;
  final String cta;
  final void Function(BuildContext ctx) onTap;

  _ServiceItem({
    required this.icon,
    required this.title,
    required this.desc,
    required this.cta,
    required this.onTap,
  });
}

class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final String cta;
  final void Function(BuildContext ctx) onTap;

  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.cta,
    required this.onTap,
  });

  static const Color kOffWhite = Color(0xFFF3F3F3);
  static const Color kDarkGray = Color(0xFF1F1F1F);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
  onTap: () => onTap(context),
  hoverColor: AppColors.darkGray.withAlpha(5), // ✅ رمادي خفيف جداً عند التحويم
  splashColor: AppColors.darkGray.withAlpha(1),
  borderRadius: BorderRadius.circular(18),
  child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: kDarkGray,
                child: Icon(icon, color: kOffWhite),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: t.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  desc,
                  style: t.bodyMedium?.copyWith(height: 1.6),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => onTap(context),
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  label: Text(cta),
                  style: TextButton.styleFrom(
                    foregroundColor: kDarkGray,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
