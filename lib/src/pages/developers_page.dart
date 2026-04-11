import 'dart:math';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/auth_dialog.dart';
import 'super_admin_dashboard.dart';

// Enterprise Colors
const Color kBg = Color(0xFFFFFFFF);
const Color kPanelBg = Color(0xFFF9F9F9);
const Color kTextMain = Color(0xFF202123);
const Color kTextSub = Color(0xFF6E6E80);
const Color kBorder = Color(0xFFE5E5E5);

class DevelopersPage extends StatefulWidget {
  const DevelopersPage({super.key});

  @override
  State<DevelopersPage> createState() => _DevelopersPageState();
}

class _DevelopersPageState extends State<DevelopersPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, authSnapshot) {
          if (authSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = authSnapshot.data;

          // 🅰️ Logged Out -> Marketing Page
          if (user == null || user.isAnonymous) {
            return const _DeveloperMarketingView();
          }

          // 🅱️ Logged In -> Real-time Data Stream
          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('tenants').doc(user.uid).snapshots(),
            builder: (context, dbSnapshot) {
              if (dbSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!dbSnapshot.hasData || !dbSnapshot.data!.exists) {
                return const Center(child: Text("Setting up dashboard..."));
              }

              final userData = dbSnapshot.data!.data() as Map<String, dynamic>;
              final role = userData['role'] ?? 'tenant';

              if (role == 'super_admin') {
                return SuperAdminDashboard(user: user);
              } else {
                // نمرر الداتا الحقيقية للداش بورد
                return _TenantDashboardView(user: user, data: userData);
              }
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// 1️⃣ Marketing View (Static)
// ==========================================
class _DeveloperMarketingView extends StatelessWidget {
  const _DeveloperMarketingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.api, size: 64, color: kTextMain),
          const SizedBox(height: 24),
          const Text("Beyond AI Platform", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: kTextMain)),
          const SizedBox(height: 12),
          const Text("Integrate powerful voice AI into your apps.", style: TextStyle(fontSize: 16, color: kTextSub)),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () => showDialog(context: context, builder: (c) => const AuthDialog()),
            style: ElevatedButton.styleFrom(
              backgroundColor: kTextMain,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Text("Log in to Dashboard"),
          )
        ],
      ),
    );
  }
}

// ==========================================
// 2️⃣ Tenant Dashboard (Real Data & Logs)
// ==========================================
class _TenantDashboardView extends StatefulWidget {
  final User user;
  final Map<String, dynamic> data;

  const _TenantDashboardView({required this.user, required this.data});

  @override
  State<_TenantDashboardView> createState() => _TenantDashboardViewState();
}

class _TenantDashboardViewState extends State<_TenantDashboardView> {
  int _selectedIndex = 0;

  // توليد مفتاح API
  Future<void> _generateApiKey() async {
    final random = Random.secure();
    final values = List<int>.generate(32, (i) => random.nextInt(255));
    final keyPart = base64UrlEncode(values).replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').substring(0, 30);
    final key = "sk_live_$keyPart";

    await FirebaseFirestore.instance
        .collection('tenants')
        .doc(widget.user.uid)
        .update({'apiKey': key});
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;

    return Row(
      children: [
        // --- Sidebar ---
        Container(
          width: 240,
          decoration: const BoxDecoration(color: kPanelBg, border: Border(right: BorderSide(color: kBorder))),
          child: Column(
            children: [
              Container(
                height: 64,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: kBorder))),
                child: const Row(children: [
                  Icon(Icons.dashboard, size: 18),
                  SizedBox(width: 12),
                  Text("Dashboard", style: TextStyle(fontWeight: FontWeight.bold))
                ]),
              ),
              const SizedBox(height: 16),
              _NavItem(icon: Icons.bar_chart, label: isAr ? 'نظرة عامة' : 'Overview', isSelected: _selectedIndex == 0, onTap: () => setState(() => _selectedIndex = 0)),
              _NavItem(icon: Icons.analytics_outlined, label: isAr ? 'تحليل مفصل' : 'Detailed Analytics', isSelected: _selectedIndex == 1, onTap: () => setState(() => _selectedIndex = 1)),
              _NavItem(icon: Icons.history, label: isAr ? 'سجلات' : 'Logs', isSelected: _selectedIndex == 2, onTap: () => setState(() => _selectedIndex = 2)),
              _NavItem(icon: Icons.vpn_key, label: 'API Keys', isSelected: _selectedIndex == 3, onTap: () => setState(() => _selectedIndex = 3)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(radius: 12, backgroundColor: Colors.grey, child: Text(widget.data['displayName']?[0] ?? "U", style: const TextStyle(fontSize: 10, color: Colors.white))),
                    const SizedBox(width: 10),
                    Expanded(child: Text(widget.data['displayName'] ?? 'User', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                  ],
                ),
              )
            ],
          ),
        ),

        // --- Main Content ---
        Expanded(
          child: Column(
            children: [
              // Top Header
              Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 32),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: kBorder))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_getTitle(_selectedIndex), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const Chip(label: Text("Production"), backgroundColor: Colors.green, labelStyle: TextStyle(color: Colors.white, fontSize: 10), materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  ],
                ),
              ),
              
              // Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: _buildView(isAr),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getTitle(int index) {
    switch(index) {
      case 0: return "Overview";
      case 1: return "Detailed Analytics";
      case 2: return "Conversation Logs";
      case 3: return "API Configuration";
      default: return "Settings";
    }
  }

  Widget _buildView(bool isAr) {
    switch (_selectedIndex) {
      case 0: return _buildOverview(isAr);
      case 1: return _buildDetailedAnalytics();
      case 2: return _buildLogsTable();
      case 3: return _buildApiKeys();
      default: return const SizedBox();
    }
  }

  // 1. Overview (Real Data)
  Widget _buildOverview(bool isAr) {
    final stats = widget.data['stats'] ?? {};
    final calls = stats['totalCalls'] ?? 0;
    final users = stats['activeUsers'] ?? 0;
    final success = stats['successRate'] ?? 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 20, runSpacing: 20,
          children: [
            _StatCard(title: "Total Conversations", value: "$calls", color: Colors.blue, icon: Icons.chat_bubble_outline),
            _StatCard(title: "Active Users", value: "$users", color: Colors.green, icon: Icons.people_outline),
            _StatCard(title: "Success Rate", value: "$success%", color: Colors.orange, icon: Icons.task_alt),
          ],
        ),
        const SizedBox(height: 40),
        const Text("Traffic Volume", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          height: 300,
          width: double.infinity,
          decoration: BoxDecoration(border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(6)),
          padding: const EdgeInsets.all(20),
          child: CustomPaint(painter: _LineChartPainter()), 
        )
      ],
    );
  }

  // 2. Detailed Analytics (Real Breakdown) 🔥
  Widget _buildDetailedAnalytics() {
    final stats = widget.data['stats'] ?? {};
    
    // قراءة الأرقام الحقيقية اللي الباك اند بيسجلها دلوقتي
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("User Actions Breakdown", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _ActionCard("Add to Cart", stats['addToCart'] ?? 0, Colors.green)),
            const SizedBox(width: 16),
            Expanded(child: _ActionCard("Remove from Cart", stats['removeFromCart'] ?? 0, Colors.red)),
            const SizedBox(width: 16),
            Expanded(child: _ActionCard("Navigate/Search", stats['navigate'] ?? 0, Colors.blue)),
            const SizedBox(width: 16),
            Expanded(child: _ActionCard("Out of Context", stats['outOfContext'] ?? 0, Colors.orange)),
          ],
        ),
      ],
    );
  }

  // 3. Logs Table (Real-time Stream) 🔥
  Widget _buildLogsTable() {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFFAFAFA),
            child: const Row(children:  [
              Expanded(flex: 1, child: Text("Time", style: TextStyle(fontWeight: FontWeight.bold, color: kTextSub, fontSize: 12))),
              Expanded(flex: 4, child: Text("Interaction", style: TextStyle(fontWeight: FontWeight.bold, color: kTextSub, fontSize: 12))),
              Expanded(flex: 2, child: Text("Action Taken", style: TextStyle(fontWeight: FontWeight.bold, color: kTextSub, fontSize: 12))),
              Expanded(flex: 1, child: Text("Status", style: TextStyle(fontWeight: FontWeight.bold, color: kTextSub, fontSize: 12))),
            ]),
          ),
          const Divider(height: 1, color: kBorder),
          
          // Live List
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('tenants')
                .doc(widget.user.uid)
                .collection('logs') // 👈 قراءة الكولكشن الفرعي
                .orderBy('timestamp', descending: true) // الأحدث أولاً
                .limit(20)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
              }
              
              final logs = snapshot.data?.docs ?? [];
              
              if (logs.isEmpty) {
                return const Padding(padding: EdgeInsets.all(32), child: Center(child: Text("No logs yet. Try simulating a chat via API.", style: TextStyle(color: kTextSub))));
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: logs.length,
                separatorBuilder: (_, __) => const Divider(height: 1, color: kBorder),
                itemBuilder: (context, index) {
                  final log = logs[index].data() as Map<String, dynamic>;
                  final action = log['action'] ?? 'general';
                  final status = log['status'] ?? 'Success';
                  final latency = log['latencyMs'] ?? 0;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 1, child: Text("${latency}ms", style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: kTextSub))),
                        Expanded(
                          flex: 4, 
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("User: ${log['userMessage']}", style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text("AI: ${log['assistantReply']}", style: const TextStyle(fontSize: 12, color: kTextSub)),
                            ],
                          )
                        ),
                        Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: _StatusBadge(label: action, color: _getActionColor(action)))),
                        Expanded(flex: 1, child: Text(status, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: status == 'Success' ? Colors.green : Colors.red))),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'addToCart': return Colors.green;
      case 'removeFromCart': return Colors.red;
      case 'navigate': return Colors.blue;
      case 'outOfContext': return Colors.orange;
      default: return Colors.grey;
    }
  }

  // 4. API Keys
  Widget _buildApiKeys() {
    final apiKey = widget.data['apiKey'];
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Secret API Key", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          const Text("This key allows you to connect your app to Beyond AI.", style: TextStyle(color: kTextSub)),
          const SizedBox(height: 24),
          if (apiKey == null)
            Center(child: ElevatedButton.icon(onPressed: _generateApiKey, icon: const Icon(Icons.vpn_key), label: const Text("Generate API Key"), style: ElevatedButton.styleFrom(backgroundColor: kTextMain, foregroundColor: Colors.white, padding: const EdgeInsets.all(20))))
          else
            Row(children: [
              Expanded(child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: kPanelBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: kBorder)), child: SelectableText(apiKey, style: const TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, color: kTextMain)))),
              const SizedBox(width: 12),
              IconButton(icon: const Icon(Icons.copy), onPressed: () {Clipboard.setData(ClipboardData(text: apiKey)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Copied!")));}, tooltip: "Copy"),
              const SizedBox(width: 8),
              IconButton(icon: const Icon(Icons.refresh, color: Colors.red), onPressed: _generateApiKey, tooltip: "Regenerate"),
            ]),
        ],
      ),
    );
  }
}

// --- Shared Components ---
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.isSelected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: isSelected ? const Color(0xFFECECF1) : Colors.transparent, borderRadius: BorderRadius.circular(6)),
        child: Row(children: [Icon(icon, size: 20, color: isSelected ? kTextMain : kTextSub), const SizedBox(width: 12), Text(label, style: TextStyle(color: isSelected ? kTextMain : kTextSub, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, fontSize: 14))]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(8), color: Colors.white),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 16),
        Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: kTextMain)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 13, color: kTextSub)),
      ]),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  const _ActionCard(this.title, this.count, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(8), color: color.withOpacity(0.05)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text("$count", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

// Minimal Line Chart
class _LineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.blueAccent..strokeWidth = 2..style = PaintingStyle.stroke;
    final path = Path();
    path.moveTo(0, size.height * 0.5);
    for (int i = 1; i <= 10; i++) {
      path.lineTo(i * (size.width / 10), size.height * 0.5 + math.sin(i) * 30);
    }
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}