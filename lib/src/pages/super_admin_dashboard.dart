import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SuperAdminDashboard extends StatefulWidget {
  final User user;
  const SuperAdminDashboard({super.key, required this.user});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  int _selectedIndex = 0;

  static const Color kBg = Color(0xFFFFFFFF);
  static const Color kSidebarBg = Color(0xFFF9F9F9);
  static const Color kTextMain = Color(0xFF202123);
  static const Color kTextSub = Color(0xFF6E6E80);
  static const Color kBorder = Color(0xFFE5E5E5);
  static const Color kAccent = Color(0xFF10A37F);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: kBg,
      // استخدام Drawer في الموبايل لعدم الزحام
      drawer: isMobile ? Drawer(child: _buildSidebar()) : null,
      appBar: isMobile ? AppBar(title: Text(_getTitle(_selectedIndex))) : null,
      body: Row(
        children: [
          // Sidebar يظهر فقط في الشاشات الكبيرة
          if (!isMobile) _buildSidebar(),

          // Main Content
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('tenants').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;
                
                int totalTenants = docs.length;
                int totalCalls = 0;
                int activeKeys = 0;
                
                for (var doc in docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final stats = data['stats'] ?? {};
                  totalCalls += (stats['totalCalls'] as int? ?? 0);
                  if (data['apiKey'] != null && data['apiKey'].toString().isNotEmpty) {
                    activeKeys++;
                  }
                }

                return Column(
                  children: [
                    // Header (يظهر فقط في الـ Desktop)
                    if (!isMobile)
                    Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: kBorder))),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_getTitle(_selectedIndex), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          Row(
                            children: [
                              const Icon(Icons.notifications_none, color: kTextSub, size: 20),
                              const SizedBox(width: 16),
                              CircleAvatar(
                                radius: 14, 
                                backgroundColor: kAccent, 
                                child: Text(widget.user.email?[0].toUpperCase() ?? "A", 
                                style: const TextStyle(fontSize: 12, color: Colors.white))
                              ),
                            ],
                          )
                        ],
                      ),
                    ),

                    // Body Views
                    Expanded(
                      child: _buildBody(docs, totalTenants, totalCalls, activeKeys),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: kSidebarBg,
        border: Border(right: BorderSide(color: kBorder)),
      ),
      child: Column(
        children: [
          Container(
            height: 64,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: kBorder))),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: kTextMain, borderRadius: BorderRadius.circular(4)),
                  child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 12),
                const Text("PLATFORM ADMIN", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.5)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SidebarItem(icon: Icons.grid_view, label: "Overview", isSelected: _selectedIndex == 0, onTap: () { setState(() => _selectedIndex = 0); if(Navigator.canPop(context)) Navigator.pop(context); }),
          _SidebarItem(icon: Icons.people_outline, label: "Tenants Directory", isSelected: _selectedIndex == 1, onTap: () { setState(() => _selectedIndex = 1); if(Navigator.canPop(context)) Navigator.pop(context); }),
          _SidebarItem(icon: Icons.key_rounded, label: "Global API Monitor", isSelected: _selectedIndex == 2, onTap: () { setState(() => _selectedIndex = 2); if(Navigator.canPop(context)) Navigator.pop(context); }),
          
          const Spacer(),
          const Divider(height: 1, color: kBorder),
          ListTile(
            leading: const Icon(Icons.logout, size: 18, color: kTextSub),
            title: const Text("Log out", style: TextStyle(fontSize: 14, color: kTextSub)),
            onTap: () => FirebaseAuth.instance.signOut(),
          )
        ],
      ),
    );
  }

  String _getTitle(int index) {
    switch(index) {
      case 0: return "Platform Overview";
      case 1: return "Tenants Management";
      case 2: return "Global API Usage Monitor";
      default: return "";
    }
  }

  Widget _buildBody(List<QueryDocumentSnapshot> docs, int totalTenants, int totalCalls, int activeKeys) {
    switch (_selectedIndex) {
      case 0: return _buildOverview(totalTenants, totalCalls, activeKeys);
      case 1: return _buildTenantsList(docs);
      case 2: return _buildApiMonitor(docs);
      default: return const SizedBox();
    }
  }

  Widget _buildOverview(int totalTenants, int totalCalls, int activeKeys) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ تم التعديل من Row إلى Wrap لحل مشكلة الـ Overflow والـ Unbounded height
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _StatCard(title: "Active Tenants", value: "$totalTenants", color: Colors.blue, width: 240),
              _StatCard(title: "Global API Calls", value: "$totalCalls", color: Colors.green, width: 240),
              _StatCard(title: "Generated Keys", value: "$activeKeys", color: Colors.orange, width: 240),
              const _StatCard(title: "Est. Revenue", value: "\$0.00", color: Colors.purple, width: 240),
            ],
          ),
          const SizedBox(height: 32),
          const Text("Live System Health: Stable", style: TextStyle(color: kAccent, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTenantsList(List<QueryDocumentSnapshot> docs) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(8)),
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: docs.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: kBorder),
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return ListTile(
              title: Text(data['displayName'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(data['email'] ?? ''),
              trailing: Text("${data['stats']?['totalCalls'] ?? 0} Calls"),
            );
          },
        ),
      ),
    );
  }

  Widget _buildApiMonitor(List<QueryDocumentSnapshot> docs) {
    final activeDocs = docs.where((d) => (d.data() as Map<String, dynamic>)['apiKey'] != null).toList();
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(8)),
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: activeDocs.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: kBorder),
          itemBuilder: (context, index) {
            final data = activeDocs[index].data() as Map<String, dynamic>;
            return ListTile(
              title: Text(data['apiKey'] ?? 'No Key', style: const TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold)),
              subtitle: Text("Owner: ${data['displayName']}"),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            );
          },
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _SidebarItem({required this.icon, required this.label, required this.isSelected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFECECF1) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isSelected ? const Color(0xFF202123) : const Color(0xFF6E6E80)),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: isSelected ? const Color(0xFF202123) : const Color(0xFF6E6E80), fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final Color color;
  final double width;
  const _StatCard({required this.title, required this.value, required this.color, required this.width});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(8), 
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF6E6E80), fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Color(0xFF202123), fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}