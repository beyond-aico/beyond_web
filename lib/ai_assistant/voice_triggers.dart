// lib/ai_assistant/voice_triggers.dart
library voice_triggers;

/// =============================
/// Wake word
/// =============================
const List<String> kWakeWords = [
  // عربي
  'يا بيوند', 'هاي بيوند', 'اوكي بيوند', 'تمام يا بيوند', 'صباح الخير يا بيوند', 'مساء الخير يا بيوند',
  // إنجليزي
  'okay beyond', 'ok beyond', 'hey beyond', 'hi beyond', 'hello beyond',
  // نُطقات شائعة
  'بايوند', 'بيوند', 'بيونت', 'بايونت',
];

String _norm(String s) => _normalizeArabic(s.toLowerCase().trim());

String _normalizeArabic(String s) {
  // تبسيط الألف/الياء/التاء المربوطة + إزالة التشكيل والتطويل
  const alif = ['أ','إ','آ','ٱ'];
  for (final a in alif) { s = s.replaceAll(a, 'ا'); }
  s = s
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('ـ', '');
  const tashkeel = ['ً','ٌ','ٍ','َ','ُ','ِ','ّ','ْ'];
  for (final t in tashkeel) { s = s.replaceAll(t, ''); }
  // مسافات مضاعفة
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  return s.trim();
}

/// نتيجة كشف Wake Word
class WakeDetectResult {
  final bool matched;
  final String cleanedUtterance; // الكلام بعد إزالة كلمة التفعيل
  const WakeDetectResult({required this.matched, required this.cleanedUtterance});
}

WakeDetectResult detectWakeWord(String utterance) {
  final s = _norm(utterance);
  for (final w in kWakeWords) {
    final ww = _norm(w);
    if (s.startsWith(ww)) {
      final cleaned = s.replaceFirst(RegExp('^${RegExp.escape(ww)}\\s*'), '').trimLeft();
      return WakeDetectResult(matched: true, cleanedUtterance: cleaned);
    }
    if (s.contains(ww)) {
      final cleaned = s.replaceFirst(ww, '').trim();
      return WakeDetectResult(matched: true, cleanedUtterance: cleaned);
    }
  }
  return const WakeDetectResult(matched: false, cleanedUtterance: '');
}

/// =============================
/// Route Intents
/// =============================
/// لكل Route: قاموس كبير بالكلمات المحتملة (عربي/عامية/إنجليزي)
const Map<String, List<String>> _routeKeywords = {
  // ---------------- Home ----------------
  '/': [
    'الرئيسيه','الرئيسية','الصفحه الرئيسيه','الصفحة الرئيسية','الرئيسي','هوم','home','البيت',
    'الموقع','الويب سايت','واجهة','الواجهه','الواجهه الرئيسيه','الواجهة الرئيسية',
    'ابدأ','start','top','بدايه','البدايه','افتح الهوم','رجعني للهوم','رجعني للرئيسيه',
    'main page','landing','landing page'
  ],

  // ---------------- About ----------------
  '/about': [
    'من نحن','عن','عنكم','عن الشركه','عن الشركة','عن بيوند','نبذه','نبذة','تعريف','تعرف',
    'مين انتو','من انتم','من احنا','اعرف عنكم','اعرف شركتكم','اعرفكم','عايز اعرف عنكم',
    'قصتكم','تاريخكم','رؤيتكم','رسالتكم','mission','vision','our mission','our vision',
    'company profile','about','about us','who are you','who are u','who you are',
    'overview','company overview','نبذه عن الشركه','نبذه عن الشركة','نبذه مختصره'
  ],

  // ---------------- Services ----------------
  '/services': [
    'الخدمات','خدماتكم','سيرفيس','services','solutions','الحلول','حلول','باقات','packages','plans',
    'عرض الخدمات','شوف الخدمات','وريني الخدمات','list services','pricing','الاسعار','الأسعار',
    'بريدج','باكيدج','الباقات','امكانيات','قدراتنا','capabilities','what you offer','what do you offer',
    'service catalog','خدمتكم','خدمتكو'
  ],

  // ---------------- Projects / Portfolio ----------------
  '/projects': [
    'المشاريع','مشاريع','اعمالنا','شغلنا','سابقتنا','سابقة الاعمال','بورتفوليو','portfolio',
    'case study','case studies','دراسات حاله','دراسات حالة','الاعمال','نماذج الشغل','اعمال سابقة',
    'work samples','our work','نماذج اعمال','نماذج مشاريع','شفت مشاريعكم','شوفوا مشاريعكم'
  ],

  // ---------------- Careers / Jobs ----------------
  '/careers': [
    'وظائف','وظيفه','وظيفة','وظايف','شغل','عايز اشتغل','انضم','التوظيف','hiring','jobs','careers',
    'join us','فرص عمل','فرصه','فرصة','تقديم','apply','submit cv','send cv','محتاج شغل','بدور على شغل',
    'job openings','vacancies','open roles','available roles'
  ],

  // ---------------- Developers / API / Docs ----------------
  '/developers': [
    'للمطورين','مطورين','ديفيلوبرز','dev','devs','developers','developer','engineering','tech',
    'api','sdk','وثائق','دوكس','docs','documentation','doc','توثيق','integration','integrations',
    'api docs','api documentation','بوابه api','developer portal','portal','postman','swagger',
    'webhooks','endpoints','technical','reference','guide','getting started','quickstart',
    'نماذج الكود','كود','شيفره','امثله api','مثال api','تجربه api'
  ],

  // ---------------- Contact ----------------
  '/contact': [
    'تواصل','اتصل','اتصل بنا','كلمني','ابعت','راسل','ارسال','اكلمكم','اكلمكو','كلمكم','كلمكو',
    'contact','reach out','email','mail','support','help','customer support','customer care',
    'book a call','احجز مكالمه','احجز مكالمة','موعد','appointment','schedule a call','talk to you',
    'send message','ارسل رساله','ارسال رسالة','عايز اتواصل','عايز اكلمكم','بيانات التواصل'
  ],
    '/legal': [
    'legal','سياسه','سياسة','الخصوصيه','الخصوصية','الشروط','terms','privacy','policy','سياسة الخصوصية','الشروط والأحكام'
  ],
};

/// عبارات توجيه/طلب عامة بنحذفها من بداية الجملة لتسهيل المطابقة
final List<RegExp> _navVerbs = [
  // عربي/عامية
  RegExp(
    r'^(روح(ي)?|اذهب(ي)?|افتح(ي)?|افتحوا|وديني|ودينا|خدني|خذني|وديني على|فتح|عرض|اعرض|'
    r'شوف(ي)?|وريني|وديني لـ|ابغى|ابي|اريد|عايز|عاوزه|اعرف|عرفني|هات|خليني|'
    r'انقلني|انقلي|navigate|نقل|نقلني)\s+',
    multiLine: false,
  ),
  // إنجليزي
  RegExp(
    r'^(go to|open|take me to|navigate to|show me|view|i want|i need|bring me|move to)\s+',
    caseSensitive: false,
  ),
];

/// كلمات “ضوضاء” تُحذف أينما ظهرت لتسهيل المطابقة
final RegExp _noise = RegExp(
  r'\b(صفحه|صفحة|section|page|بتاعت|بتاع|ال|the)\b',
  caseSensitive: false,
);

String _stripNavVerb(String s) {
  var out = _norm(s);
  for (final rx in _navVerbs) {
    out = out.replaceFirst(rx, '');
  }
  out = out.replaceAll(_noise, ' ');
  out = out.replaceAll(RegExp(r'\s+'), ' ');
  return out.trim();
}

/// نتيجة مطابقة Route
class RouteMatch {
  final String? route;           // null = مفيش نية واضحة
  final String cleanedUtterance; // الكلام بعد تنظيف الأفعال/الضوضاء
  final String keywordMatched;   // الكلمة التي طابقت
  const RouteMatch({
    required this.route,
    required this.cleanedUtterance,
    required this.keywordMatched,
  });
}

/// يحاول يستنتج المقصود أي قسم
RouteMatch detectRouteIntent(String utterance) {
  final cleaned = _stripNavVerb(utterance);
  final s = _norm(cleaned);

  for (final entry in _routeKeywords.entries) {
    for (final kw in entry.value) {
      final k = _norm(kw);

      // مطابقات قوية: تطابق كامل أو كلمة مفصولة بمسافة
      if (s == k || s.startsWith('$k ') || s.endsWith(' $k') || s.contains(' $k ')) {
        return RouteMatch(route: entry.key, cleanedUtterance: cleaned, keywordMatched: kw);
      }

      // احتواء عام (لكلمات معبرة طولها >= 3)
      if (s.contains(k) && k.length >= 3) {
        return RouteMatch(route: entry.key, cleanedUtterance: cleaned, keywordMatched: kw);
      }
    }
  }

  return RouteMatch(route: null, cleanedUtterance: cleaned, keywordMatched: '');
}

/// =============================
/// Unified helper
/// =============================
class WakeOrRoute {
  final bool wakeMatched;
  final String? route;
  final String cleanedUtterance;
  const WakeOrRoute({
    required this.wakeMatched,
    required this.route,
    required this.cleanedUtterance,
  });
}

WakeOrRoute detectWakeWordOrRoute(String utterance) {
  final wake = detectWakeWord(utterance);
  final intent = detectRouteIntent(wake.matched ? wake.cleanedUtterance : utterance);
  return WakeOrRoute(
    wakeMatched: wake.matched,
    route: intent.route,
    cleanedUtterance: intent.cleanedUtterance,
  );
}
