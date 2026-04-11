import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  // ===== Theme =====
  static const Color kOffWhite = Color(0xFFF3F3F3);
  static const Color kDarkGray = Color(0xFF1F1F1F);
  static const Color kTextBlack = Colors.black;

  bool _isArabic(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = _isArabic(context);

    // قياسات عامة
    final w = MediaQuery.of(context).size.width;
    final isNarrow = w < 860;

    // ====== النصوص (كما هي) ======
    final aboutTitle = isAr ? 'About Us' : 'About Us';
    final aboutSubtitle = isAr
        ? 'منصة SaaS واستوديو تطوير برمجيات بتركيز على الذكاء الاصطناعي—نحو تحويل الأفكار إلى منتجات رقمية حقيقية قابلة للنمو.'
        : 'A SaaS platform and software studio focused on AI—turning ideas into real, scalable digital products.';

    final visionTitle = isAr ? 'رؤيتنا' : 'Our Vision';
    final missionTitle = isAr ? 'مهمتنا' : 'Our Mission';
    final visionText = isAr
        ? 'إنشاء عالم حيث تستطيع التجارب الرقمية التفكير والتكيف والتواصل مثل البشر - مما يجعل التكنولوجيا تبدو سهلة في كل مكان.'
        : 'To create a world where digital experiences think, adapt, and connect like humans — making technology feel effortless, everywhere.';
    final missionText = isAr
        ? 'تصميم أنظمة ذكية - من التطبيقات إلى الذكاء الاصطناعي - قادرة على فهم القصد، والعمل بشكل مستقل، وتمكين الشركات من توسيع نطاق التفاعلات الشبيهة بالتفاعلات البشرية عبر كل نقطة اتصال.'
        : 'To design intelligent systems — from apps to AI — that understand intent, act autonomously, and empower businesses to scale human-like interactions across every touchpoint.';

    final valuesTitle = isAr ? 'قيمنا' : 'Our Values';
    final List<(String, String)> values = isAr
        ? [
            ('السرعة الذكية', 'سرعة إنجاز مع قرارات هندسية عملية وقياس للأثر.'),
            ('الجودة', 'كود نظيف، مراجعات صارمة، وتحسين مستمر مدفوع بالبيانات.'),
            ('الأمان والخصوصية', 'حماية البيانات والامتثال جزء من التصميم—not add-on.'),
            ('تركيز على الأثر', 'المساعد ليس دردشة فقط—بل محرك تحويل ونمو.'),
          ]
        : [
            ('Smart Velocity', 'Deliver fast, learn faster.'),
            ('Quality', 'Every line reviewed, every feature refined.'),
            ('Security & Privacy', 'Built-in trust from day one.'),
            ('Impact First', 'Every action drives measurable growth.'),
          ];

    final processTitle = isAr ? 'منهجيتنا' : 'Our Process';
    final List<(_StepTitle, _StepBody)> steps = isAr
        ? [
            (const _StepTitle('اكتشاف'), const _StepBody('مواءمة الأهداف وحالات الاستخدام ومؤشرات النجاح.')),
            (const _StepTitle('التصميم'), const _StepBody('واجهة واضحة حديثة تركّز على رحلة المستخدم.')),
            (const _StepTitle('التطوير'), const _StepBody('هندسة Web/Mobile قابلة للتوسّع وقابلة للقياس.')),
            (const _StepTitle('دمج المساعد'), const _StepBody('زرّ داخل الواجهة + بروتوكول reply/effects للتنفيذ الفوري.')),
            (const _StepTitle('الإطلاق'), const _StepBody('تهيئة الإنتاج والمراقبة والأمان.')),
            (const _StepTitle('التحسين'), const _StepBody('تحليلات، تجارب A/B، وتكرار مستمر على النتائج.')),
          ]
        : [
            (const _StepTitle('Discovery'), const _StepBody('1. Discovery We uncover what truly matters — aligning vision, users, and measurable success.')),
            (const _StepTitle('Design'), const _StepBody('Clear, modern UI focused on user journeys.')),
            (const _StepTitle('Build'), const _StepBody('We engineer scalable, high-performance systems built to evolve and measure impact.')),
            (const _StepTitle('Assistant Integration'), const _StepBody('We bring intelligence into your product — assistants that act, reply, and learn.')),
            (const _StepTitle('Launch'), const _StepBody('We deploy with precision — tested, secured, and ready to perform at scale.')),
            (const _StepTitle('Improve'), const _StepBody('We learn from data, iterate fast, and keep your product getting smarter every cycle.')),
          ];

    final aiEngineTitle = isAr ? 'AI Engine' : 'AI Engine';

    final tailCards = [
      (isAr ? 'Compliance' : 'Compliance',
       isAr ? 'التزام بالمعايير وأفضل الممارسات.' : 'Adherence to standards and best practices.'),
      (isAr ? 'Privacy' : 'Privacy',
       isAr ? 'حماية بيانات المستخدمين أولويتنا.' : 'User data protection is a priority.'),
      (isAr ? 'Security' : 'Security',
       isAr ? 'تأمين البنية والتطبيقات من الأساس.' : 'Secure by design across stack.'),
      (isAr ? 'Reliability' : 'Reliability',
       isAr ? 'منظومة مراقبة وتحسين مستمر.' : 'Monitoring and continuous improvement.'),
    ];

    return Scaffold(
      backgroundColor: kOffWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ===== Hero (بدون أي تعديل) =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  bottom: BorderSide(color: Color(0x11000000), width: 1),
                ),
                image: DecorationImage(
                  image: const AssetImage('assets/images/background3.png'),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.white.withAlpha(5),
                    BlendMode.srcATop,
                  ),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        aboutTitle,
                        textAlign: TextAlign.center,
                        style: t.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: kTextBlack,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        aboutSubtitle,
                        textAlign: TextAlign.center,
                        style: t.titleMedium?.copyWith(
                          color: kDarkGray.withOpacity(0.85),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/legal'),
                        icon: const Icon(Icons.privacy_tip_outlined),
                        label: Text(isAr ? 'شاهد سياسة الخصوصية' : 'See our Privacy Policy'),
                        style: TextButton.styleFrom(
                          foregroundColor: kDarkGray,
                          textStyle: (t.titleSmall ?? t.bodyMedium)
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 36),

            // ===== بقية الصفحة (نفس الترتيب والنصوص، ستايل مختلف) =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Vision + Mission (كروت Split بصريًا)
                  _RowOrColumn(
                    horizontal: !isNarrow,
                    gap: 16,
                    children: [
                      _InfoCardSplit(
                        title: visionTitle,
                        body: visionText,
                        icon: Icons.visibility_outlined,
                      ),
                      _InfoCardSplit(
                        title: missionTitle,
                        body: missionText,
                        icon: Icons.flag_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Values (نفس العناوين والنصوص — شكل كروت مصغّرة)
                  Text(valuesTitle,
                      style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  if (!isNarrow)
                    _EqualGrid(
                      children: [
                        for (final v in values)
                          _ValueCardCompact(title: v.$1, body: v.$2),
                      ],
                    )
                  else
                    _ValuesCarousel(values: values),

                  const SizedBox(height: 28),

                  // Process (Timeline عمودي أنيق)
                  Text(processTitle,
                      style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  _Timeline(
                    steps: [
                      for (int i = 0; i < 6; i++)
                        _TimelineStepData(
                          index: i + 1,
                          title: steps[i].$1.text,
                          body: steps[i].$2.text,
                        ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // AI Engine (كارت Split صغير)
                  Text(aiEngineTitle,
                      style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  const _AiEngineSplitCard(),

                  const SizedBox(height: 28),

                  // Tail cards (كروت صغيرة موحّدة)
                  _EqualGrid(
                    children: [
                      for (final c in tailCards)
                        _InfoCardBadge(title: c.$1, body: c.$2),
                    ],
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showPrivacySheet(BuildContext context, {required bool isAr}) {
    // لم نعد نستخدمها هنا
  }
}

// ====== Widgets مساعدة جديدة/محدّثة ======

class _RowOrColumn extends StatelessWidget {
  final bool horizontal;
  final double gap;
  final List<Widget> children;
  const _RowOrColumn({required this.horizontal, required this.gap, required this.children});

  @override
  Widget build(BuildContext context) {
    if (horizontal) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: children[0]),
          SizedBox(width: gap),
          Expanded(child: children[1]),
        ],
      );
    }
    return Column(
      children: [
        children[0],
        SizedBox(height: gap),
        children[1],
      ],
    );
  }
}

// كارت Split (بادج داكن + نص)
class _InfoCardSplit extends StatelessWidget {
  final String title;
  final String body;
  final IconData icon;
  const _InfoCardSplit({required this.title, required this.body, required this.icon});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0x11000000)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // شريط جانبي صغير مع الأيقونة
          Container(
            width: 64,
            decoration: const BoxDecoration(
              color: _AboutColors.badgeBg,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
            ),
            child: const SizedBox(height: 140),
          ),
          // محتوى
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BadgeIcon(icon: icon),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: t.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            )),
                        const SizedBox(height: 6),
                        Text(
                          body,
                          style: t.bodyMedium?.copyWith(
                            color: Colors.black87,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// كارت قيم صغير
class _ValueCardCompact extends StatelessWidget {
  final String title;
  final String body;
  const _ValueCardCompact({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0x11000000)),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BadgeIcon(icon: Icons.star_border_rounded),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: t.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: _AboutColors.text,
                    )),
                const SizedBox(height: 4),
                Text(
                  body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Timeline
class _Timeline extends StatelessWidget {
  final List<_TimelineStepData> steps;
  const _Timeline({required this.steps});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < steps.length; i++)
          _TimelineStep(
            data: steps[i],
            isLast: i == steps.length - 1,
          ),
      ],
    );
  }
}

class _TimelineStepData {
  final int index;
  final String title;
  final String body;
  _TimelineStepData({required this.index, required this.title, required this.body});
}

class _TimelineStep extends StatelessWidget {
  final _TimelineStepData data;
  final bool isLast;
  const _TimelineStep({required this.data, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // عمود المؤشر
        Column(
          children: [
            _NumberDot(number: data.index),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: const Color(0x22000000),
              ),
          ],
        ),
        const SizedBox(width: 12),
        // الكارت
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0x11000000)),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.title,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  data.body,
                  style: t.bodyMedium?.copyWith(
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// AI Engine: split card صغير
class _AiEngineSplitCard extends StatelessWidget {
  const _AiEngineSplitCard();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = Directionality.of(context) == TextDirection.rtl;

    final String engineBody = isAr
        ? 'نستخدم حزمة نماذج وطبقات مكوّنة داخليًا بهدف تقديم مساعد داخل التطبيق يفهم السياق وينفّذ أوامر مثل فتح الأقسام أو إضافة عناصر للسلة. تفاصيل التنفيذ والتهيئة الداخلية ليست للنشر العام، وقد نحدثها من وقت لآخر لضمان الأداء والجودة.'
        : 'We use an internally configured stack of models and layers to power an in-app assistant that understands context and executes actions (e.g., open sections, add to cart). Implementation and tuning details are proprietary and may evolve over time to ensure performance and quality.';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0x11000000)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const _BadgeIcon(icon: Icons.memory_outlined),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
              child: Text(
                engineBody,
                style: t.bodyMedium?.copyWith(height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Tail cards ببادج تحقق
class _InfoCardBadge extends StatelessWidget {
  final String title;
  final String body;
  const _InfoCardBadge({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0x11000000)),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BadgeIcon(icon: Icons.verified_outlined),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: t.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: t.bodySmall?.copyWith(
                    color: Colors.black87,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Grid helper (كما كان)
class _EqualGrid extends StatelessWidget {
  final List<Widget> children;
  const _EqualGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w >= 1000 ? 4 : (w >= 760 ? 3 : 2);
    return LayoutBuilder(
      builder: (_, cons) {
        final span = (cons.maxWidth - (16 * (cols - 1))) / cols;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final c in children) SizedBox(width: span, child: c),
          ],
        );
      },
    );
  }
}

// Carousel للقيم (كما كان مع شكل الكارت الجديد)
class _ValuesCarousel extends StatefulWidget {
  final List<(String, String)> values;
  const _ValuesCarousel({required this.values});

  @override
  State<_ValuesCarousel> createState() => _ValuesCarouselState();
}

class _ValuesCarouselState extends State<_ValuesCarousel> {
  late final PageController _pc;

  @override
  void initState() {
    super.initState();
    _pc = PageController(viewportFraction: 0.86);
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 155,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pc,
            itemCount: widget.values.length,
            itemBuilder: (_, i) {
              final v = widget.values[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _ValueCardCompact(title: v.$1, body: v.$2),
              );
            },
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => _pc.previousPage(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut),
              icon: const Icon(Icons.chevron_left_rounded),
              tooltip: 'Prev',
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () => _pc.nextPage(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut),
              icon: const Icon(Icons.chevron_right_rounded),
              tooltip: 'Next',
            ),
          ),
        ],
      ),
    );
  }
}

// عناصر التايملاين
class _NumberDot extends StatelessWidget {
  final int number;
  const _NumberDot({required this.number});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: _AboutColors.badgeBg,
      child: Text(
        '$number',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    }
}

// بادج أيقونة موحّد (نسخة مبسّطة وصحيحة)
class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  const _BadgeIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: _AboutColors.badgeBg,
      child: Icon(icon, size: 16, color: Colors.white),
    );
  }
}

// ألوان داخلية
class _AboutColors {
  static const Color badgeBg = _CareersPalette.darkGray; // reuse tone
  static const Color text = Colors.black;
}

// إعادة استخدام لون داكن من Careers-like palette
class _CareersPalette {
  static const Color darkGray = Color(0xFF1F1F1F);
}

// ====== (من الملف الأصلي) صغار مساعدين للنوع ======
class _StepTitle {
  final String text;
  const _StepTitle(this.text);
}

class _StepBody {
  final String text;
  const _StepBody(this.text);
}

// ====== AI Engine القسم القديم (للتوافق إن لزم) ======
// ignore: unused_element
class _AiEngineSection extends StatelessWidget {
  const _AiEngineSection();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = Directionality.of(context) == TextDirection.rtl;

    final String engineBody = isAr
        ? 'نستخدم حزمة نماذج وطبقات مكوّنة داخليًا بهدف تقديم مساعد داخل التطبيق يفهم السياق وينفّذ أوامر مثل فتح الأقسام أو إضافة عناصر للسلة. تفاصيل التنفيذ والتهيئة الداخلية ليست للنشر العام، وقد نحدثها من وقت لآخر لضمان الأداء والجودة.'
        : 'We use an internally configured stack of models and layers to power an in-app assistant that understands context and executes actions (e.g., open sections, add to cart). Implementation and tuning details are proprietary and may evolve over time to ensure performance and quality.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0x11000000)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        engineBody,
        style: t.bodyMedium?.copyWith(height: 1.5),
      ),
    );
  }
}
