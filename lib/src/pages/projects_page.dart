// lib/src/pages/projects_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/app_constants.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  // تم حذف AnimationController لعدم الحاجة لرسالة Soon بعد الآن

  bool _isArabic(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = _isArabic(context);
    final title = isAr ? 'المشاريع' : 'Projects';
    final subtitle = isAr
        ? 'عيّنة من أعمالنا في تطوير الويب والموبايل وحلول الأنظمة المتكاملة.'
        : 'A sample of our work across web, mobile, and integrated system solutions.';

    final projects = _projectsData(isAr);

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ===== Hero Section =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0x11000000), width: 1),
                ),
                image: DecorationImage(
                  image: AssetImage(AppAssets.heroBackground),
                  fit: BoxFit.cover,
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

            const SizedBox(height: 28),

            // ===== Projects Grid =====
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      int cross = 3;
                      if (w < 1100) cross = 2;
                      if (w < 720) cross = 1;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: projects.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cross,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.0, // جعل الكروت أكثر تناسقاً
                        ),
                        itemBuilder: (context, i) {
                          return _ProjectCardPro(data: projects[i], isAr: isAr);
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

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
                        isAr ? 'هل تريد عرضاً لمشروعك القادم؟' : 'Ready for your next project?',
                        textAlign: TextAlign.center,
                        style: t.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGray,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: () => context.go('/contact'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkGray,
                          foregroundColor: AppColors.offWhite,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        child: Text(isAr ? 'تواصل معنا' : 'Contact Us'),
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

  // ✅ تحديث قائمة المشاريع للمشاريع الثلاثة المطلوبة
  List<_ProjectData> _projectsData(bool isAr) => [
        _ProjectData(
          title: isAr ? 'مساعد بازوكا الذكي' : 'Bazooka AI Assistant',
          desc: isAr
              ? 'مساعد مدمج في التطبيق لتسهيل عمليات الطلب وخدمة العملاء من خلال الذكاء الاصطناعي.'
              : 'In-app AI assistant facilitating ordering and customer support for F&B.',
          stack: 'Flutter, LLM, Firebase',
          image: 'images/projects/bazooka.png', // ✅ تحديث الصورة والامتداد
          badges: isAr ? ['ذكاء اصطناعي', 'مطاعم'] : ['AI', 'F&B'],
        ),
        _ProjectData(
          title: isAr ? 'مشروع الجراج' : 'ElGarage App',
          desc: isAr
              ? 'تطبيق متكامل بباك اند يعالج جداول الصيانة الدورية، قطع الغيار، والتنبيهات الذكية للمستخدمين.'
              : 'Full-stack platform for maintenance scheduling, spare parts management, and smart alerts.',
          stack: 'Flutter, Node.js, Database',
          image: 'images/projects/elgarage.png', // ✅ تحديث الصورة والامتداد
          badges: isAr ? ['نظام متكامل', 'سيارات'] : ['Full System', 'Automotive'],
        ),
        _ProjectData(
          title: isAr ? 'موقع مقاولات البغدادي' : 'Boghdady Construction',
          desc: isAr
              ? 'موقع ويب احترافي لشركة البغدادي للمقاولات، يعرض سابقة الأعمال والمشاريع الضخمة بشكل عصري.'
              : 'Professional corporate website for Boghdady Construction showcasing major projects.',
          stack: 'Flutter Web',
          image: 'images/projects/boghdady.png', // ✅ تحديث الصورة والامتداد
          badges: isAr ? ['ويب', 'مقاولات'] : ['Web', 'Construction'],
        ),
      ];
}

class _ProjectCardPro extends StatefulWidget {
  final _ProjectData data;
  final bool isAr;
  const _ProjectCardPro({required this.data, required this.isAr});

  @override
  State<_ProjectCardPro> createState() => _ProjectCardProState();
}

class _ProjectCardProState extends State<_ProjectCardPro> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final d = widget.data;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: _hover ? (Matrix4.identity()..scale(1.012)) : Matrix4.identity(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _hover ? Colors.black12 : Colors.black.withOpacity(0.05)),
          boxShadow: [
            if (_hover)
              const BoxShadow(color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, 6)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/contact'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(
                  d.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFF2F2F2),
                    child: const Icon(Icons.broken_image_outlined, size: 40, color: Colors.black38),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(
                  d.title,
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    d.desc,
                    style: t.bodyMedium?.copyWith(height: 1.5, color: Colors.black87),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.layers_outlined, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(d.stack, style: t.bodySmall, overflow: TextOverflow.ellipsis),
                    ),
                    Text(
                      widget.isAr ? 'التفاصيل' : 'Details',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectData {
  final String title, desc, stack, image;
  final List<String> badges;
  _ProjectData({required this.title, required this.desc, required this.stack, required this.image, required this.badges});
}