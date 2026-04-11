import 'package:flutter/material.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  static const Color kOffWhite = Color(0xFFF3F3F3);
  static const Color kDarkGray = Color(0xFF1F1F1F);
  static const Color kTextBlack = Colors.black;

  bool _isArabic(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = _isArabic(context);

    final title = isAr ? 'الصفحة القانونية' : 'Legal Page';
    final subtitle = isAr
        ? 'سياسات الخصوصية، شروط الاستخدام، والإسناد لنماذج ومكتبات طرف ثالث.'
        : 'Privacy policy, terms of use, and attributions for third-party models & libraries.';

    return Scaffold(
      backgroundColor: kOffWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ===== Hero =====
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
                        title,
                        textAlign: TextAlign.center,
                        style: t.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: kTextBlack,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: t.titleMedium?.copyWith(
                          color: kDarkGray.withAlpha(85),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ===== Sections =====
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionCard(
                        title: isAr ? 'سياسة الخصوصية' : 'Privacy Policy',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PBox(isAr
                                ? 'نحترم خصوصيتك ونجمع أقل قدر ممكن من البيانات لتقديم الخدمة. تشمل البيانات التي قد تُجمع: معلومات الاتصال التي ترسلها لنا عبر نموذج التواصل، وبيانات الاستخدام الفنية (مثل نوع المتصفح والصفحات التي تزورها) بهدف تحسين الأداء.'
                                : 'We respect your privacy and collect the minimum necessary data to deliver the service. This may include contact details you submit via our contact form, and technical usage data (e.g., browser type and visited pages) to improve performance.'),
                            _PBox(isAr
                                ? 'نستخدم إجراءات أمنية معقولة لحماية بياناتك. لا نبيع بياناتك لطرف ثالث. قد نشارك بيانات محدودة مع مزودي خدمة موثوقين بغرض التشغيل، وفق اتفاقيات معالجة بيانات مناسبة.'
                                : 'We employ reasonable security measures to protect your data. We do not sell your data to third parties. We may share limited information with trusted processors for operations under appropriate data processing agreements.'),
                            _PBox(isAr
                                ? 'يمكنك مراسلتنا لحذف بياناتك أو طلب نسخة منها. بتقديمك معلوماتك، فإنك توافق على معالجة بياناتك وفقًا لهذه السياسة.'
                                : 'You may contact us to request deletion or a copy of your data. By submitting your information, you consent to its processing under this policy.'),
                          ],
                        ),
                      ),
                      _SectionCard(
                        title: isAr ? 'شروط الاستخدام' : 'Terms of Use',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PBox(isAr
                                ? 'باستخدامك خدمات Beyond AI، فإنك توافق على عدم إساءة الاستخدام، وعدم محاولة الوصول غير المصرح به، وعدم انتهاك القوانين أو حقوق الملكية الفكرية.'
                                : 'By using Beyond AI services, you agree not to misuse the service, attempt unauthorized access, or violate laws or intellectual property rights.'),
                            _PBox(isAr
                                ? 'يُقدّم المنتج "كما هو" و"حسب الإتاحة"، دون ضمانات صريحة أو ضمنية. قد نقوم بتعديل الخدمة أو إيقافها كليًا أو جزئيًا في أي وقت.'
                                : 'The product is provided “as is” and “as available,” without express or implied warranties. We may modify or discontinue the service, in whole or in part, at any time.'),
                            _PBox(isAr
                                ? 'أنت مسؤول عن الامتثال لأي قوانين مطبّقة في نطاقك، بما في ذلك سياسات البيانات والمحتوى. قد نضع حدود استخدام معقولة (Rate Limits) ونوقف الوصول عند إساءة الاستخدام.'
                                : 'You are responsible for complying with applicable laws in your jurisdiction, including data and content policies. We may apply reasonable rate limits and suspend access in cases of abuse.'),
                          ],
                        ),
                      ),
                      _SectionCard(
                        title:
                            isAr ? 'الإسناد والرخص' : 'Attributions & Licenses',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SubTitle(isAr
                                ? 'نماذج ومكتبات طرف ثالث'
                                : 'Third-party Models & Libraries'),
                            _PBox(isAr
                                ? 'يعتمد محرّك الذكاء الاصطناعي لدينا على نماذج مفتوحة الوزن عالية الأداء، مع تهيئة دقيقة (Fine-tuning) للّغة العربية المصرية وسلوك مخصّص للتطبيقات. يتم تطبيق طبقات أمان وتصفية وسياسات استخدام متوافقة.'
                                : 'Our AI engine builds on high-performance open-weight models, with fine-tuning for Egyptian-Arabic and app-oriented behaviors. We apply safety layers, filtering, and compliant usage policies.'),
                            const SizedBox(height: 6),
                            _Bullet(isAr
                                ? 'الاستعمال يتم وفقًا لشروط رُخص المشاريع الأصلية، مع الإسناد المناسب عند اللزوم.'
                                : 'Usage complies with original project licenses, with appropriate attribution as required.'),
                            _Bullet(isAr
                                ? 'قد نستخدم نماذج/مكونات من مزودين متعددين وفق رخصهم، دون الإفصاح عن تفاصيل الملكية التنفيذية الخاصة بنا.'
                                : 'We may incorporate models/components from multiple providers under their licenses, without disclosing proprietary implementation details.'),
                            const SizedBox(height: 12),

                            _SubTitle(isAr
                                ? 'إشارة إلى نموذج أساس'
                                : 'Reference to a Base Model'),
                            _PBox(isAr
                                ? 'جزء من خط أنابيبنا قد يستند إلى نموذج مفتوح الوزن مثل ‎deepseek-ai/DeepSeek-R1-Distill-Qwen-32B‎، مع تعديلات/تهيئة داخلية. يخضع أي استخدام أو توزيع لشروط رخصته الأصلية. سيتم تضمين نص الرخصة الكامل والإسناد المطلوب في هذا القسم عند الإطلاق.'
                                : 'Parts of our pipeline may leverage an open-weight model such as deepseek-ai/DeepSeek-R1-Distill-Qwen-32B, with internal adjustments/tuning. Any use or distribution is subject to its original license. Full license text and required attribution will be included here at launch.'),
                            const SizedBox(height: 6),
                            _Note(isAr
                                ? 'ملاحظة: عند تزويدنا بنص الرخصة الرسمي، سنعرضه هنا حرفيًا ونضيف روابط الإسناد المطلوبة.'
                                : 'Note: Once we receive the official license text, we will display it verbatim here and add required attribution links.'),
                          ],
                        ),
                      ),
                      _SectionCard(
                        title: isAr
                            ? 'التغييرات على هذه الصفحة'
                            : 'Changes to this Page',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PBox(isAr
                                ? 'قد نقوم بتحديث سياسة الخصوصية والشروط والإسناد من وقت لآخر. تاريخ آخر تحديث سيظهر أسفل الصفحة.'
                                : 'We may update the privacy policy, terms, and attributions from time to time. The last updated date will appear at the bottom of this page.'),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                (isAr ? 'آخر تحديث: ' : 'Last updated: ') +
                                    _dateLabel(DateTime.now()),
                                style: t.bodySmall?.copyWith(
                                  color: Colors.black54,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  static String _dateLabel(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}

// ===== Components =====

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

/// فقرة داخل بوكس أبيض موحّد
class _PBox extends StatelessWidget {
  final String text;
  const _PBox(this.text);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x11000000)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: t.bodyMedium?.copyWith(height: 1.6, color: Colors.black87),
      ),
    );
  }
}

class _SubTitle extends StatelessWidget {
  final String text;
  const _SubTitle(this.text);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Text(
        text,
        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 6, start: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.check_circle_outline, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  const _Note(this.text);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x11000000)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: t.bodySmall?.copyWith(height: 1.5, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
