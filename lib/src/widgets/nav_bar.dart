// lib/src/widgets/nav_bar.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart'; 
import 'auth_dialog.dart';
import '../utils/app_constants.dart'; // ✅ تم استخدامه الآن في الكود

// تم ربط الألوان بالثوابت لتقليل الأخطاء
const Color kOffWhite = AppColors.offWhite;
const Color kDarkGray = AppColors.darkGray;
const Color kTextBlack = AppColors.textBlack;
const Color kActiveBg = Color(0xFFE7E7E7);
const Color kEmphBg = Color(0xFF121212);

// Layout constants - تم التأكد من استخدامها جميعاً
const double _appBarHeight = 64;
const double _maxWidth = 1100;
const double _compactBp = 980;
const double _midDenseBp = 1180;

class TopNavBar extends StatelessWidget {
  final String currentRoute;
  final bool isArabic;
  final void Function(String route) onTapRoute;
  final VoidCallback onToggleLanguage;

  const TopNavBar({
    super.key,
    required this.currentRoute,
    required this.isArabic,
    required this.onTapRoute,
    required this.onToggleLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    // ✅ تم تحديث textScaleFactor للنسخة الحديثة textScaler
    final clampedFactor = mq.textScaler.scale(1.0).clamp(0.85, 1.08);

    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(clampedFactor)),
      child: Container(
        height: _appBarHeight,
        decoration: const BoxDecoration(
          color: kOffWhite,
          boxShadow: [
            BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 2)),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, cons) {
            final isCompact = cons.maxWidth < _compactBp;
            final isMidDense = !isCompact && cons.maxWidth < _midDenseBp;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 24),
                  child: _buildContent(context, isCompact, isMidDense),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isCompact, bool isMidDense) {
    final items = <_NavItem>[
      const _NavItem('الرئيسية', 'Home', '/'),
      const _NavItem('من نحن', 'About', '/about'),
      const _NavItem('الخدمات', 'Services', '/services'),
      const _NavItem('المشاريع', 'Projects', '/projects'),
      const _NavItem('وظائف', 'Careers', '/careers'),
      const _NavItem('تواصل', 'Contact', '/contact'),
    ];
    const developers = _NavItem('للمطورين', 'Developers', '/developers', isEmphasized: true);

    Widget buildAuthButton() {
      return StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData && !snapshot.data!.isAnonymous) {
            final user = snapshot.data!;
            final String displayName = user.displayName ?? user.email?.split('@')[0] ?? 'User';
            
            return PopupMenuButton<String>(
              tooltip: isArabic ? 'حسابي' : 'Account',
              offset: const Offset(0, 45),
              surfaceTintColor: Colors.white, 
              color: Colors.white,
              onSelected: (value) {
                if (value == 'logout') {
                  FirebaseAuth.instance.signOut();
                } else if (value == 'dashboard') {
                  context.go('/developers');
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'dashboard',
                  child: Text(isArabic ? 'لوحة التحكم' : 'Dashboard'),
                ),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout, size: 16, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(isArabic ? 'خروج' : 'Logout', style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: kActiveBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.withAlpha(51)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person, size: 18, color: kDarkGray),
                    const SizedBox(width: 8),
                    Text(
                      displayName,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: kDarkGray),
                    ),
                  ],
                ),
              ),
            );
          } else {
            return TextButton.icon(
              onPressed: () => showDialog(context: context, builder: (_) => const AuthDialog()),
              icon: const Icon(Icons.login, size: 18),
              label: Text(isArabic ? 'دخول' : 'Log In', style: const TextStyle(fontWeight: FontWeight.w700)),
              style: TextButton.styleFrom(foregroundColor: kDarkGray),
            );
          }
        },
      );
    }

    if (isCompact) {
      return Row(
        children: [
          _Brand(isArabic: isArabic),
          const Spacer(),
          IconButton(
            onPressed: onToggleLanguage,
            icon: const Icon(Icons.language, size: 20),
            tooltip: isArabic ? 'English' : 'العربية',
          ),
          buildAuthButton(),
          const SizedBox(width: 8),
          _MenuButton(
            isArabic: isArabic,
            currentRoute: currentRoute,
            onTap: (route) => context.go(route),
            menuItems: [...items, developers],
          ),
        ],
      );
    }

    return Row(
      children: [
        _Brand(isArabic: isArabic),
        const SizedBox(width: 20),
        Expanded(
          child: _ScrollableNavRow(
            isArabic: isArabic,
            items: items,
            currentRoute: currentRoute,
            onTap: (route) => context.go(route),
            dense: isMidDense, // ✅ تم تمرير المتغير المطلوب
          ),
        ),
        TextButton(
          onPressed: onToggleLanguage,
          child: Text(isArabic ? 'EN' : 'عربي', style: const TextStyle(fontWeight: FontWeight.bold, color: kDarkGray)),
        ),
        const SizedBox(width: 12),
        _DevelopersCTA(
          label: isArabic ? developers.labelAr : developers.labelEn,
          route: developers.route,
          isActive: currentRoute == developers.route,
          onTap: (route) => context.go(route),
        ),
        const SizedBox(width: 12),
        buildAuthButton(),
      ],
    );
  }
}

class _Brand extends StatelessWidget {
  final bool isArabic;
  const _Brand({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => context.go('/'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.asset(
              'assets/images/logo.png',
              width: 28, height: 28, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.bolt, size: 28, color: kDarkGray),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Beyond AI',
            style: (t.titleLarge ?? const TextStyle()).copyWith(fontWeight: FontWeight.w900, fontSize: 22, color: kTextBlack),
          ),
        ],
      ),
    );
  }
}

class _ScrollableNavRow extends StatelessWidget {
  final bool isArabic;
  final List<_NavItem> items;
  final String currentRoute;
  final void Function(String route) onTap;
  final bool dense;

  const _ScrollableNavRow({required this.isArabic, required this.items, required this.currentRoute, required this.onTap, required this.dense});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.labelLarge!;
    final textStyle = base.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: dense ? (base.fontSize != null ? base.fontSize! * 0.95 : 13.3) : base.fontSize,
      height: 1.0,
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final it in items) ...[
            _NavButton(
              label: isArabic ? it.labelAr : it.labelEn,
              route: it.route,
              isActive: currentRoute == it.route,
              onTap: onTap,
              textStyle: textStyle, // ✅ تم تمرير المتغير المطلوب
            ),
            SizedBox(width: dense ? 10 : 16),
          ],
        ],
      ),
    );
  }
}

class _DevelopersCTA extends StatelessWidget {
  final String label, route;
  final bool isActive;
  final void Function(String route) onTap;

  const _DevelopersCTA({required this.label, required this.route, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => onTap(route),
      style: ElevatedButton.styleFrom(
        backgroundColor: kEmphBg,
        foregroundColor: Colors.white,
        elevation: isActive ? 2 : 1,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, height: 1.0)),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label, route;
  final bool isActive;
  final void Function(String route) onTap;
  final TextStyle textStyle;

  const _NavButton({required this.label, required this.route, required this.isActive, required this.onTap, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    final fg = isActive ? kDarkGray : kTextBlack.withAlpha(235);
    final bg = isActive ? kActiveBg : Colors.transparent;

    return TextButton(
      onPressed: () => onTap(route),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        backgroundColor: bg,
        foregroundColor: fg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ).copyWith(
        // ✅ تم حل مشكلة hoverColor باستخدام overlayColor الحديثة
        overlayColor: WidgetStateProperty.all(fg.withAlpha(13)),
      ),
      child: Text(label, style: textStyle.copyWith(color: fg)),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final bool isArabic;
  final String currentRoute;
  final void Function(String route) onTap;
  final List<_NavItem> menuItems;

  const _MenuButton({required this.isArabic, required this.currentRoute, required this.onTap, required this.menuItems});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: isArabic ? 'القائمة' : 'Menu',
      surfaceTintColor: Colors.white,
      color: Colors.white,
      onSelected: onTap,
      itemBuilder: (context) => menuItems.map((it) => PopupMenuItem<String>(
        value: it.route,
        child: Row(
          children: [
            if (currentRoute == it.route) const Icon(Icons.check, size: 16),
            if (currentRoute == it.route) const SizedBox(width: 6),
            Text(isArabic ? it.labelAr : it.labelEn, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      )).toList(),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: kDarkGray, borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.menu, color: kOffWhite, size: 22),
      ),
    );
  }
}

class _NavItem {
  final String labelAr, labelEn, route;
  final bool isEmphasized;
  const _NavItem(this.labelAr, this.labelEn, this.route, {this.isEmphasized = false});
}