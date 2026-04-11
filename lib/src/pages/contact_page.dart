import 'dart:async';
import 'dart:convert'; // JSON
import 'dart:ui' show ImageFilter;

import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart'; // اختياري

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  static const Color kOffWhite = Color(0xFFF3F3F3);
  static const Color kDarkGray = Color(0xFF1F1F1F);
  static const Color kTextBlack = Colors.black;

  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  String _topic = 'general'; // general | project | api | careers | support
  bool _consent = true;
  bool _submitting = false;

  bool _isArabic(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _companyCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final isAr = _isArabic(context);
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text(isAr ? 'من فضلك صحّح الحقول المطلوبة.' : 'Please fix the required fields.'),
      ));
      return;
    }
    if (!_consent) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text(isAr ? 'يجب الموافقة على سياسة الخصوصية.' : 'You must agree to the privacy policy.'),
      ));
      return;
    }

    setState(() => _submitting = true);
    try {
      // Endpoint Cloud Run / Functions v2
      const endpoint = 'https://sendcontactemail-zx3grtfjbq-uc.a.run.app';

      // نجهز الحمولة بالمفاتيح المضبوطة
      final payload = {
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'company': _companyCtrl.text.trim(),
        'subject': _subjectCtrl.text.trim().isEmpty ? _topic : _subjectCtrl.text.trim(),
        'message': _messageCtrl.text.trim(),
        'topic': _topic,
        'url': Uri.base.toString(),
      };

      // قبل الإرسال للتأكد
      debugPrint('[Contact] Payload => ${jsonEncode(payload)}');

      final res = await http
          .post(
            Uri.parse(endpoint),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 20));

      bool success = res.statusCode >= 200 && res.statusCode < 300;
      String serverMsg = '';
      try {
        final json = jsonDecode(res.body);
        if (json is Map) {
          success = (json['success'] == true) || success;
          serverMsg = (json['message'] as String?) ?? '';
        }
      } catch (_) {
        // مش JSON؟ هنكتفي بالـ status
      }

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isAr ? 'تم الإرسال بنجاح 👍' : 'Sent successfully 👍')),
        );
        _formKey.currentState!.reset();
        _nameCtrl.clear();
        _emailCtrl.clear();
        _companyCtrl.clear();
        _subjectCtrl.clear();
        _messageCtrl.clear();
        setState(() {
          _topic = 'general';
          _consent = true;
        });
        return;
      }

      // فشل — أظهر رسالة مفهومة
      final msg = serverMsg.isNotEmpty
          ? serverMsg
          : (res.body.isNotEmpty
              ? res.body
              : (isAr ? 'تعذّر الإرسال. من فضلك جرّب لاحقًا.' : 'Failed to send. Please try again.'));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

      // Fallback mailto (اختياري)
      final mailtoUri = Uri(
        scheme: 'mailto',
        path: 'beyond.aico@gmail.com',
        queryParameters: {
          'subject': '[Beyond AI] Contact (fallback)',
          'body':
              'Name: ${_nameCtrl.text.trim()}\nEmail: ${_emailCtrl.text.trim()}\nCompany: ${_companyCtrl.text.trim()}\nTopic: $_topic\n\nMessage:\n${_messageCtrl.text.trim()}',
        },
      );
      unawaited(launchUrl(mailtoUri));
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isAr ? 'المهلة انتهت. حاول مرة أخرى.' : 'Request timed out. Please try again.'),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isAr ? 'حصل خطأ غير متوقع. حاول لاحقًا.' : 'Unexpected error. Please try again.'),
      ));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = _isArabic(context);

    final title = isAr ? 'تواصل معنا' : 'Contact Us';
    final subtitle = isAr
        ? 'احكي لنا عن مشروعك أو اطلب مفتاح API أو اسألنا أي شيء—نردّ عليك بسرعة.'
        : 'Tell us about your project, request an API key, or ask anything—we respond fast.';
    final infoTitle = isAr ? 'معلومات التواصل' : 'Contact Info';
    final address = isAr ? 'القاهرة، مصر (عمل هجين)' : 'Cairo, Egypt (Hybrid)';
    const email = 'hello@beyond-ai.dev';
    const phone = '+20 100 000 0000'; // اختياري — بدّله لاحقًا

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
                    Colors.white.withOpacity(0.5),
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
                          color: kDarkGray.withOpacity(0.85),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ===== Form + Info =====
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final twoCols = w >= 980;

                      final inputTheme = InputDecorationTheme(
                        filled: true,
                        fillColor: Colors.white,
                        hintStyle: const TextStyle(color: Colors.black54),
                        labelStyle: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.black.withOpacity(0.06)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Colors.black, width: 1.2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Colors.redAccent),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
                        ),
                      );

                      return Flex(
                        direction: twoCols ? Axis.horizontal : Axis.vertical,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ---- Glass Form ----
                          Flexible(
                            flex: 3,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withOpacity(0.65),
                                          Colors.white.withOpacity(0.45),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      border: Border.all(color: const Color(0x11000000)),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                                    child: Container(
                                      padding: const EdgeInsets.all(20),
                                      alignment: Alignment.centerLeft,
                                      child: Theme(
                                        data: Theme.of(context).copyWith(
                                          inputDecorationTheme: inputTheme,
                                        ),
                                        child: Form(
                                          key: _formKey,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                isAr ? 'أرسل رسالة' : 'Send a message',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleLarge
                                                    ?.copyWith(
                                                      fontWeight: FontWeight.w800,
                                                      color: Colors.black,
                                                    ),
                                              ),
                                              const SizedBox(height: 14),

                                              Wrap(
                                                spacing: 12,
                                                runSpacing: 12,
                                                children: [
                                                  SizedBox(
                                                    width: twoCols ? (w - 32) * 0.5 - 24 : w,
                                                    child: TextFormField(
                                                      controller: _nameCtrl,
                                                      validator: (v) => (v == null || v.trim().isEmpty)
                                                          ? (isAr ? 'مطلوب' : 'Required')
                                                          : null,
                                                      decoration: InputDecoration(
                                                        labelText: isAr ? 'الاسم الكامل' : 'Full name',
                                                        prefixIcon: const Icon(Icons.person_outline),
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: twoCols ? (w - 32) * 0.5 - 24 : w,
                                                    child: TextFormField(
                                                      controller: _emailCtrl,
                                                      keyboardType: TextInputType.emailAddress,
                                                      validator: (v) {
                                                        final s = v?.trim() ?? '';
                                                        final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(s);
                                                        return ok ? null : (isAr ? 'بريد غير صالح' : 'Invalid email');
                                                      },
                                                      decoration: InputDecoration(
                                                        labelText: isAr ? 'البريد الإلكتروني' : 'Email',
                                                        prefixIcon: const Icon(Icons.alternate_email),
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: twoCols ? (w - 32) * 0.5 - 24 : w,
                                                    child: TextFormField(
                                                      controller: _companyCtrl,
                                                      decoration: InputDecoration(
                                                        labelText: isAr ? 'الشركة (اختياري)' : 'Company (optional)',
                                                        prefixIcon: const Icon(Icons.business_outlined),
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: twoCols ? (w - 32) * 0.5 - 24 : w,
                                                    child: TextFormField(
                                                      controller: _subjectCtrl,
                                                      // ⭐ subject مش مطلوب — لو فاضي هنستخدم topic
                                                      validator: (_) => null,
                                                      decoration: InputDecoration(
                                                        labelText: isAr ? 'الموضوع (اختياري)' : 'Subject (optional)',
                                                        prefixIcon: const Icon(Icons.subject_outlined),
                                                      ),
                                                    ),
                                                  ),

                                                  // Topic chips
                                                  SizedBox(
                                                    width: w,
                                                    child: _TopicChips(
                                                      value: _topic,
                                                      onChanged: (v) => setState(() => _topic = v),
                                                      isAr: isAr,
                                                    ),
                                                  ),

                                                  // Message
                                                  SizedBox(
                                                    width: w,
                                                    child: TextFormField(
                                                      controller: _messageCtrl,
                                                      maxLines: 8,
                                                      validator: (v) => (v == null || v.trim().length < 10)
                                                          ? (isAr
                                                              ? 'اكتب رسالة أوضح (10+ حروف).'
                                                              : 'Please write a clearer message (10+ chars).')
                                                          : null,
                                                      decoration: InputDecoration(
                                                        labelText: isAr ? 'الرسالة' : 'Message',
                                                        alignLabelWithHint: true,
                                                        prefixIcon: const Icon(Icons.message_outlined),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              const SizedBox(height: 8),

                                              CheckboxListTile(
                                                value: _consent,
                                                onChanged: (v) => setState(() => _consent = v ?? false),
                                                controlAffinity: ListTileControlAffinity.leading,
                                                contentPadding: EdgeInsets.zero,
                                                title: Text(
                                                  isAr
                                                      ? 'أوافق على سياسة الخصوصية واستخدام بياناتي للتواصل.'
                                                      : 'I agree to the privacy policy and consent to being contacted.',
                                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
                                                ),
                                              ),

                                              const SizedBox(height: 8),

                                              Align(
                                                alignment: AlignmentDirectional.centerEnd,
                                                child: ElevatedButton.icon(
                                                  onPressed: _submitting ? null : _submit,
                                                  icon: _submitting
                                                      ? const SizedBox(
                                                          width: 16,
                                                          height: 16,
                                                          child: CircularProgressIndicator(strokeWidth: 2),
                                                        )
                                                      : const Icon(Icons.send_outlined, size: 18),
                                                  label: Text(
                                                    _submitting
                                                        ? (isAr ? 'جاري الإرسال...' : 'Sending...')
                                                        : (isAr ? 'إرسال' : 'Send'),
                                                  ),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: kDarkGray,
                                                    foregroundColor: kOffWhite,
                                                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(18),
                                                    ),
                                                    elevation: 0,
                                                  ),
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
                            ),
                          ),

                          SizedBox(width: twoCols ? 16 : 0, height: twoCols ? 0 : 16),

                          // ---- Info card ----
                          Flexible(
                            flex: 2,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withOpacity(0.80),
                                          Colors.white.withOpacity(0.60),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      border: Border.all(color: const Color(0x11000000)),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                    child: Container(
                                      padding: const EdgeInsets.all(18),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            infoTitle,
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  color: kTextBlack,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                          const SizedBox(height: 12),
                                          const _ContactLine(icon: Icons.mail_outline, label: email),
                                          const _ContactLine(icon: Icons.phone_outlined, label: phone),
                                          _ContactLine(icon: Icons.place_outlined, label: address),

                                          const SizedBox(height: 14),
                                          Divider(color: Colors.black.withOpacity(0.08), height: 1),
                                          const SizedBox(height: 14),

                                          Text(
                                            isAr ? 'ساعات العمل' : 'Working hours',
                                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                  color: kTextBlack,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            isAr ? 'الأحد - الخميس، 10ص - 6م' : 'Sun - Thu, 10am - 6pm',
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                  color: Colors.black87,
                                                ),
                                          ),

                                          const SizedBox(height: 14),
                                          Divider(color: Colors.black.withOpacity(0.08), height: 1),
                                          const SizedBox(height: 14),

                                          const _SocialRow(),
                                          const SizedBox(height: 6),

                                          Text(
                                            isAr ? 'سنعود إليك خلال 24 ساعة عمل.' : 'We’ll get back within 1 business day.',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: Colors.black54,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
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
}

// ===== Widgets =====

class _ContactLine extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ContactLine({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black87),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.black87,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: unused_element
class _ChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ChipButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      avatar: Icon(icon, size: 16, color: Colors.black87),
      label: Text(label, style: const TextStyle(color: Colors.black87)),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.black.withOpacity(0.12)),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class _TopicChips extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final bool isAr;
  const _TopicChips({required this.value, required this.onChanged, required this.isAr});

  @override
  Widget build(BuildContext context) {
    final items = <(String, String)>[
      ('general', isAr ? 'عام' : 'General'),
      ('project', isAr ? 'مشروع' : 'Project'),
      ('api', 'API'),
      ('careers', isAr ? 'وظائف' : 'Careers'),
      ('support', isAr ? 'دعم' : 'Support'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(isAr ? 'الموضوع' : 'Topic',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                )),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final it in items)
              ChoiceChip(
                label: Text(it.$2),
                selected: value == it.$1,
                onSelected: (_) => onChanged(it.$1),
                showCheckmark: false,
                selectedColor: Colors.black,
                labelStyle: TextStyle(
                  color: value == it.$1 ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: value == it.$1 ? Colors.black : Colors.black.withOpacity(0.12),
                  ),
                ),
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
          ],
        ),
      ],
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        _SocialIcon(
          icon: FontAwesomeIcons.linkedin,
          label: 'LinkedIn',
          url: '', // عدّل اللينك
        ),
        SizedBox(width: 10),
        _SocialIcon(
          icon: FontAwesomeIcons.github,
          label: 'GitHub',
          url: '', // عدّل اللينك
        ),
        SizedBox(width: 10),
        _SocialIcon(
          icon: FontAwesomeIcons.facebook,
          label: 'Facebook',
          url: '', // عدّل اللينك
        ),
      ],
    );
  }
}

class _SocialIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final String url;

  const _SocialIcon({
    required this.icon,
    required this.label,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black.withOpacity(0.12)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            FaIcon(icon, size: 16, color: Colors.black87),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}
