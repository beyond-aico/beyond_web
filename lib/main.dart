// lib/main.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_strategy/url_strategy.dart'; // استيراد المكتبةimport 'package:provider/provider.dart';
import 'package:go_router/go_router.dart'; // ✅ إضافة المكتبة

import 'ai_assistant/assistant_fab.dart';
import 'ai_assistant/assistant_service.dart';
import 'firebase_options.dart';
import 'src/pages/about_page.dart';
import 'src/pages/careers_page.dart';
import 'src/pages/contact_page.dart';
import 'src/pages/developers_page.dart';
import 'src/pages/home_page.dart';
import 'src/pages/legal_page.dart';
import 'src/pages/projects_page.dart';
import 'src/pages/services_page.dart';
import 'src/widgets/app_footer.dart';
import 'src/widgets/nav_bar.dart';

// ✅ تعريف مفاتيح التنقل المركزية
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

// ✅ إعداد GoRouter الاحترافي
final goRouter = GoRouter(
  initialLocation: '/',
  navigatorKey: _rootNavigatorKey,
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        // نمرر المحتوى المتغير (child) للـ Shell
        return MainShell(currentRoute: state.matchedLocation, child: child);
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomePage()),
        GoRoute(path: '/about', builder: (context, state) => const AboutPage()),
        GoRoute(path: '/services', builder: (context, state) => const ServicesPage()),
        GoRoute(path: '/projects', builder: (context, state) => const ProjectsPage()),
        GoRoute(path: '/careers', builder: (context, state) => const CareersPage()),
        GoRoute(path: '/developers', builder: (context, state) => const DevelopersPage()),
        GoRoute(path: '/contact', builder: (context, state) => const ContactPage()),
        GoRoute(path: '/legal', builder: (context, state) => const LegalPage()),
      ],
    ),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
setPathUrlStrategy();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const BeyondAIweb());
}

class BeyondAIweb extends StatefulWidget {
  const BeyondAIweb({super.key});
  @override
  State<BeyondAIweb> createState() => _BeyondAIwebState();
}

class _BeyondAIwebState extends State<BeyondAIweb> {
  final Locale _locale = const Locale('en');

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VoiceAssistant(
        userId: 'initializing...',
        sessionId: 'initial',
        localeCode: _locale.languageCode,
      ),
      child: MaterialApp.router( // ✅ تحويل لـ router
        routerConfig: goRouter,
        title: 'Beyond AI',
        debugShowCheckedModeBanner: false,
        locale: _locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        theme: _buildTheme(Brightness.light),
        themeMode: ThemeMode.light,
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    // ... (نفس كود الثيم الخاص بك بدون تغيير)
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.black,
        brightness: brightness,
        primary: Colors.black,
        surface: isDark ? const Color(0xFF121212) : const Color(0xFFF3F3F3),
      ),
      textTheme: base.textTheme.apply(fontFamily: 'Cairo'),
    );
  }
}

class MainShell extends StatefulWidget {
  final Widget child; // ✅ المحتوى المتغير القادم من الراوتر
  final String currentRoute;
  const MainShell({super.key, required this.child, required this.currentRoute});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  String? _uid;
  String? _sessionId;
  bool _assistantReady = false;

Future<void> _ensureAuth() async {
    try {
      final auth = FirebaseAuth.instance;
      // لو مفيش يوزر، بنحاول نسجل دخول مجهول
      if (auth.currentUser == null) {
        await auth.signInAnonymously();
      }
      _uid = auth.currentUser?.uid;
    } catch (e) {
      // يفضل تخليها null أو تتعامل معاها في الـ Provider عشان Firestore ميرفضش
      _uid = 'guest-user'; 
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _ensureAuth();
      _sessionId = DateTime.now().millisecondsSinceEpoch.toRadixString(36);

      if (mounted) {
        final va = Provider.of<VoiceAssistant>(context, listen: false);
        va.updateCredentials(newUid: _uid!, newSession: _sessionId!);
        // ✅ توجيه المساعد لاستخدام GoRouter
        va.onRouteDetected = (route) => context.go(route);
        setState(() => _assistantReady = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(74),
        child: TopNavBar(
          currentRoute: widget.currentRoute,
          isArabic: isAr,
          onTapRoute: (route) => context.go(route), // ✅ استخدام context.go
          onToggleLanguage: () { /* منطق تغيير اللغة */ },
        ),
      ),
      body: Column(
        children: [
          Expanded(child: widget.child), // ✅ عرض الصفحة المطلوبة
          const AppFooter(),
        ],
      ),
      floatingActionButton: _assistantReady ? const AssistantFab() : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}