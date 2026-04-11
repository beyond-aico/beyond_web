import 'package:flutter/material.dart';

class CareersPage extends StatefulWidget {
  const CareersPage({super.key});

  @override
  State<CareersPage> createState() => _CareersPageState();
}

class _CareersPageState extends State<CareersPage> {
  // ===== Theme Colors =====
  static const Color kOffWhite = Color(0xFFF3F3F3);
  static const Color kDarkGray = Color(0xFF1F1F1F);
  static const Color kTextBlack = Colors.black;

  // ===== Search & Filters =====
  final TextEditingController _searchCtrl = TextEditingController();
  String _dept = 'all'; // all, engineering, sales, marketing
  String _type = 'all'; // all, fulltime, parttime, contract, internship

  // ===== Culture Slider =====
  final PageController _cultureCtrl = PageController(viewportFraction: 0.92);
  // ignore: unused_field
  final int _cultureIndex = 0;

  bool _isArabic(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _cultureCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isAr = _isArabic(context);

    // ===== Hero Text =====
    final title = isAr ? 'الوظائف' : 'Careers';
    final subtitle = isAr
        ? 'انضم إلى فريق Beyond AI لبناء تطبيقات حديثة وتجارب ذكاء اصطناعي مؤثرة.'
        : 'Join Beyond AI to build modern apps and impactful AI experiences.';

    // ===== Culture items (slider) =====

    // ===== Filters data =====
    final departments = <_FilterChipData>[
      _FilterChipData('all', isAr ? 'الكل' : 'All'),
      _FilterChipData('engineering', isAr ? 'هندسة' : 'Engineering'),
      _FilterChipData('sales', isAr ? 'مبيعات' : 'Sales'),
      _FilterChipData('marketing', isAr ? 'تسويق' : 'Marketing'),
    ];

    final types = <_FilterChipData>[
      _FilterChipData('all', isAr ? 'الكل' : 'All'),
      _FilterChipData('fulltime', isAr ? 'دوام كامل' : 'Full-time'),
      _FilterChipData('parttime', isAr ? 'دوام جزئي' : 'Part-time'),
      _FilterChipData('contract', isAr ? 'عقد' : 'Contract'),
      _FilterChipData('internship', isAr ? 'تدريب' : 'Internship'),
    ];

    // ===== Data & filtering =====
    final allJobs = _jobsData(isAr);
    final q = _searchCtrl.text.trim().toLowerCase();

    final filtered = allJobs.where((j) {
      final byDept = _dept == 'all' || j.dept == _dept;
      final byType = _type == 'all' || j.type == _type;
      final byTxt = q.isEmpty ||
          j.title.toLowerCase().contains(q) ||
          j.location.toLowerCase().contains(q) ||
          (j.summary?.toLowerCase().contains(q) ?? false) ||
          (j.tags ?? []).any((t) => t.toLowerCase().contains(q));
      return byDept && byType && byTxt;
    }).toList();

    return Scaffold(
      backgroundColor: kOffWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ===== Hero (unchanged) =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0x11000000), width: 1),
                ),
                image: DecorationImage(
                  image: AssetImage('assets/images/background3.png'),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.white54, BlendMode.srcATop),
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

            const SizedBox(height: 18),

           
            const SizedBox(height: 6),

            // ===== Filters (unified white chips) =====
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Search
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 260, maxWidth: 380),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search, color: kDarkGray),
                            hintText: isAr ? 'ابحث عن وظيفة...' : 'Search roles...',
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0x22000000)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0x22000000)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: kDarkGray, width: 1),
                            ),
                          ),
                        ),
                      ),

                      // Dept
                      _FilterGroup(
                        label: isAr ? 'القسم:' : 'Department:',
                        children: departments.map((d) {
                          final selected = _dept == d.key;
                          return ChoiceChip(
                            selected: selected,
                            showCheckmark: false,
                            label: Text(d.label),
                            labelStyle: TextStyle(
                              color: kDarkGray,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                            ),
                            backgroundColor: Colors.white,
                            selectedColor: Colors.white,
                            side: BorderSide(
                              color: selected ? kDarkGray : const Color(0x22000000),
                              width: selected ? 1.2 : 1.0,
                            ),
                            onSelected: (_) => setState(() => _dept = d.key),
                            shape: StadiumBorder(
                              side: BorderSide(color: selected ? kDarkGray : const Color(0x22000000)),
                            ),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          );
                        }).toList(),
                      ),

                      // Type
                      _FilterGroup(
                        label: isAr ? 'النوع:' : 'Type:',
                        children: types.map((d) {
                          final selected = _type == d.key;
                          return ChoiceChip(
                            selected: selected,
                            showCheckmark: false,
                            label: Text(d.label),
                            labelStyle: TextStyle(
                              color: kDarkGray,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                            ),
                            backgroundColor: Colors.white,
                            selectedColor: Colors.white,
                            side: BorderSide(
                              color: selected ? kDarkGray : const Color(0x22000000),
                              width: selected ? 1.2 : 1.0,
                            ),
                            onSelected: (_) => setState(() => _type = d.key),
                            shape: StadiumBorder(
                              side: BorderSide(color: selected ? kDarkGray : const Color(0x22000000)),
                            ),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 6),

            // ===== Jobs "Title View" =====
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final isTwoCols = w >= 900;
                      final cardW = isTwoCols ? (w - 16) / 2 : w; // 16 = spacing
                      final items = filtered;

                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          for (final job in items)
                            SizedBox(width: cardW, child: _JobTitleTile(job: job, isAr: isAr)),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),
          ],
        ),
      ),
    );
  }

  // ===== Data =====
  List<_JobData> _jobsData(bool isAr) => [
        _JobData(
          title: isAr ? 'Senior Backend Engineer' : 'Senior Backend Engineer',
          dept: 'engineering',
          type: 'fulltime',
          location: isAr ? 'القاهرة (هجين)' : 'Cairo (Hybrid)',
          summary: isAr ? 'قيادة تصميم وتنفيذ الخدمات الخلفية، بنية نظيفة، اختبارات، وتوسّع.'
                         : 'Lead backend design/implementation, clean architecture, testing & scale.',
          tags: ['Node.js', 'TypeScript', 'PostgreSQL', 'Cloud', 'CI/CD'],
        ),
        _JobData(
          title: isAr ? 'Junior Backend Engineer' : 'Junior Backend Engineer',
          dept: 'engineering',
          type: 'fulltime',
          location: isAr ? 'القاهرة (مكتب/هجين)' : 'Cairo (On-site/Hybrid)',
          summary: isAr ? 'تنفيذ APIs ومهام تكامل، كتابة كود نظيف، تعلّم سريع مع مراجعات كود.'
                         : 'Build APIs & integrations, write clean code, learn fast with code reviews.',
          tags: ['Node.js', 'REST', 'Basics of SQL', 'Git'],
        ),
        _JobData(
          title: isAr ? 'Flutter/Dart Developer (ويب وموبايل)' : 'Flutter/Dart Developer (Web & Mobile)',
          dept: 'engineering',
          type: 'contract',
          location: isAr ? 'القاهرة (مرن)' : 'Cairo (Flexible)',
          summary: isAr ? 'بناء مواقع وتطبيقات Flutter/Dart بواجهات أنيقة وتجربة سلسلة.'
                         : 'Build Flutter/Dart web & mobile apps with polished UI/UX.',
          tags: ['Flutter', 'Dart', 'Responsive UI', 'Web', 'Mobile'],
        ),
        _JobData(
          title: isAr ? 'Sales Executive' : 'Sales Executive',
          dept: 'sales',
          type: 'fulltime',
          location: isAr ? 'القاهرة' : 'Cairo',
          summary: isAr ? 'تواصل وتهيئة فرص وتعاونات—دور يعتمد على العلاقات والنتائج.'
                         : 'Drive outreach, opportunities & collaborations—relationship-led role.',
          tags: isAr ? ['تواصل', 'علاقات', 'عروض'] : ['Outreach', 'Relations', 'Pitching'],
        ),
        _JobData(
          title: isAr ? 'Junior Digital Marketer (Content)' : 'Junior Digital Marketer (Content)',
          dept: 'marketing',
          type: 'parttime',
          location: isAr ? 'القاهرة (مرن)' : 'Cairo (Flexible)',
          summary: isAr ? 'كتابة محتوى للسوشيال والويب، تنسيق جداول، ومساعدة في تنفيذ الحملات.'
                         : 'Write social/web content, schedule posts, and assist with campaigns.',
          tags: isAr ? ['محتوى', 'سوشيال', 'SEO أساسيات'] : ['Content', 'Social', 'Basic SEO'],
        ),
      ];
}

// ===== Components =====

// ignore: unused_element
class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(
          label,
          style: t.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: _CareersPageState.kDarkGray,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(child: Divider(height: 1, color: Color(0x22000000))),
      ],
    );
  }
}

class _FilterGroup extends StatelessWidget {
  final String label;
  final List<Widget> children;
  const _FilterGroup({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        Text(
          label,
          style: t.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: _CareersPageState.kDarkGray,
          ),
        ),
        Wrap(spacing: 6, runSpacing: 6, children: children),
      ],
    );
  }
}

class _CultureItem {
  final IconData icon;
  final String title;
  final String text;
  _CultureItem({required this.icon, required this.title, required this.text});
}

// Compact culture card (white bg, black text)
// ignore: unused_element
class _CultureCardCompact extends StatelessWidget {
  final _CultureItem item;
  const _CultureCardCompact({required this.item});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0x14000000)),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2))],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: _CareersPageState.kDarkGray,
              child: Icon(item.icon, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _CareersPageState.kTextBlack,
                      )),
                  const SizedBox(height: 2),
                  Text(
                    item.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall?.copyWith(color: Colors.black87, height: 1.35),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Slider arrows (dark bg, white icon)
// ignore: unused_element
class _ArrowButton extends StatelessWidget {
  final Alignment alignment;
  final VoidCallback onTap;
  final bool isRight;
  const _ArrowButton({required this.alignment, required this.onTap, required this.isRight});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Material(
        color: _CareersPageState.kDarkGray,
        shape: const CircleBorder(),
        elevation: 1.5,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 30,
            height: 30,
            child: Icon(isRight ? Icons.chevron_right : Icons.chevron_left, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// ===== Title View Job Tile =====
class _JobTitleTile extends StatelessWidget {
  final _JobData job;
  final bool isAr;
  const _JobTitleTile({required this.job, required this.isAr});

  IconData _deptIcon(String key) {
    switch (key) {
      case 'engineering':
        return Icons.code;
      case 'sales':
        return Icons.handshake_outlined;
      case 'marketing':
        return Icons.campaign_outlined;
      default:
        return Icons.work_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0x14000000)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x0B000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header line
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: _CareersPageState.kDarkGray,
                child: Icon(_deptIcon(job.dept), size: 16, color: Colors.white),
              ),
              const SizedBox(width: 8),
              _MiniChip(label: _deptLabel(job.dept, isAr)),
              const SizedBox(width: 6),
              _MiniChip(label: _typeLabel(job.type, isAr)),
              const Spacer(),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 11,
                    backgroundColor: _CareersPageState.kDarkGray,
                    child: Icon(Icons.place_outlined, size: 12, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  Text(job.location, style: t.bodySmall),
                ],
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Title
          Text(
            job.title,
            style: t.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: _CareersPageState.kTextBlack,
            ),
          ),

          if (job.summary != null) ...[
            const SizedBox(height: 4),
            Text(
              job.summary!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.bodySmall?.copyWith(height: 1.5, color: Colors.black87),
            ),
          ],

          // Tags — unified white chips
          if ((job.tags ?? []).isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: (job.tags!.take(3)).map((tg) {
                return InputChip(
                  label: Text(tg),
                  labelStyle: const TextStyle(color: _CareersPageState.kDarkGray, fontWeight: FontWeight.w600),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                  onPressed: null,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0x22000000)),
                  shape: const StadiumBorder(side: BorderSide(color: Color(0x22000000))),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 10),

          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/contact'),
              icon: const Icon(Icons.send_outlined, size: 16, color: Colors.white),
              label: Text(isAr ? 'قدّم الآن' : 'Apply now'),
              style: TextButton.styleFrom(
                backgroundColor: _CareersPageState.kDarkGray,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _deptLabel(String key, bool isAr) {
    switch (key) {
      case 'engineering':
        return isAr ? 'هندسة' : 'Engineering';
      case 'sales':
        return isAr ? 'مبيعات' : 'Sales';
      case 'marketing':
        return isAr ? 'تسويق' : 'Marketing';
      default:
        return isAr ? 'عام' : 'General';
    }
  }

  static String _typeLabel(String key, bool isAr) {
    switch (key) {
      case 'fulltime':
        return isAr ? 'دوام كامل' : 'Full-time';
      case 'parttime':
        return isAr ? 'دوام جزئي' : 'Part-time';
      case 'contract':
        return isAr ? 'عقد' : 'Contract';
      case 'internship':
        return isAr ? 'تدريب' : 'Internship';
      default:
        return isAr ? 'غير محدد' : 'Unspecified';
    }
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  const _MiniChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      labelStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        color: _CareersPageState.kDarkGray,
      ),
      backgroundColor: Colors.white,
      side: const BorderSide(color: Color(0x22000000)),
      shape: const StadiumBorder(side: BorderSide(color: Color(0x22000000))),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 10),
    );
  }
}

// ===== Models =====
class _JobData {
  final String title;
  final String dept; // engineering, sales, marketing
  final String type; // fulltime, parttime, contract, internship
  final String location;
  final String? summary;
  final List<String>? tags;

  _JobData({
    required this.title,
    required this.dept,
    required this.type,
    required this.location,
    this.summary,
    this.tags,
  });
}

class _FilterChipData {
  final String key;
  final String label;
  _FilterChipData(this.key, this.label);
}
