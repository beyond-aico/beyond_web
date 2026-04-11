import 'package:beyond_ai/src/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart'; // ✅ إضافة الاستيراد

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  static const Color kOffWhite = Color(0xFFF3F3F3);
  static const Color kDarkGray = Color(0xFF1F1F1F);

  // روابط السوشيال (عدّلها لو عندك لينكات نهائية)
  static const String _linkedinUrl = '';
  static const String _githubUrl   = '';
  static const String _facebookUrl = '';

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    final t = Theme.of(context).textTheme;
    final year = DateTime.now().year;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(96),
          border: const Border(
            top: BorderSide(color: Color(0x11000000), width: 1),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final mobile = w < 600;

            final copyright = Text(
              '© $year Beyond AI — ${isAr ? "Where Ideas Go Real" : "Where Ideas Go Real"}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.bodySmall?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
              textAlign: mobile ? TextAlign.center : TextAlign.start,
            );

            // روابط قانونية — كلها تروح لـ /legal
            final legalLinks = Wrap(
              alignment: mobile ? WrapAlignment.center : WrapAlignment.end,
              spacing: 6,
              runSpacing: 0,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: const [
                _FooterLink(labelEn: 'Privacy', labelAr: 'الخصوصية', route: '/legal'),
                _FooterLink(labelEn: 'Terms',   labelAr: 'الشروط',   route: '/legal'),
                _FooterLink(labelEn: 'Attributions', labelAr: 'الإسناد', route: '/legal'),
              ],
            );

            final socials = Wrap(
              alignment: mobile ? WrapAlignment.center : WrapAlignment.end,
              spacing: 6,
              children: [
                _IconMini(
                  tooltip: 'LinkedIn',
                  icon: const FaIcon(FontAwesomeIcons.linkedin, size: 16, color: kDarkGray),
                  onTap: () => _open(_linkedinUrl),
                ),
                _IconMini(
                  tooltip: 'GitHub',
                  icon: const FaIcon(FontAwesomeIcons.github, size: 16, color: kDarkGray),
                  onTap: () => _open(_githubUrl),
                ),
                _IconMini(
                  tooltip: 'Facebook',
                  icon: const FaIcon(FontAwesomeIcons.facebook, size: 16, color: kDarkGray),
                  onTap: () => _open(_facebookUrl),
                ),
              ],
            );

            if (mobile) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  copyright,
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(child: legalLinks),
                      const SizedBox(width: 8),
                      socials,
                    ],
                  ),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: copyright),
                const SizedBox(width: 8),
                legalLinks,
                const SizedBox(width: 6),
                socials,
              ],
            );
          },
        ),
      ),
    );
  }
}

// ====== Widgets مساعدة ======

class _FooterLink extends StatelessWidget {
  final String labelEn;
  final String labelAr;
  final String route;
  const _FooterLink({required this.labelEn, required this.labelAr, required this.route});

  @override
  Widget build(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    return TextButton(
      onPressed: () => context.go(route), // ✅ استخدام context.go بدلاً من Navigator
      style: TextButton.styleFrom(
        foregroundColor: AppColors.darkGray,
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      ),
      child: Text(isAr ? labelAr : labelEn),
    );
  }
}

class _IconMini extends StatelessWidget {
  final String tooltip;
  final Widget icon;
  final VoidCallback onTap;
  const _IconMini({required this.tooltip, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: icon,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      splashRadius: 16,
    );
  }
}
