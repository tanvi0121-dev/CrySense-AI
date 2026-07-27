import 'package:flutter/material.dart';
import '../services/token_service.dart';
import 'auth_screen.dart';
import 'baby_list_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;

  // ================= LOGOUT =================
  Future<void> _logout() async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text("Confirm Logout"),
        content: const Text(
          "Are you sure you want to logout?",
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            child: const Text("Logout"),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await TokenService.clearTokens();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EDFF),
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: const Color(0xFF9B7EDE),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 🔹 BABY PROFILE
          _sectionTitle("Baby Profile"),
          _settingsTile(
            icon: Icons.child_care,
            title: "Manage Baby Profiles",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BabyListScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 25),

          // 🔹 PREFERENCES
          _sectionTitle("Preferences"),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SwitchListTile(
              value: notificationsEnabled,
              onChanged: (v) {
                setState(() {
                  notificationsEnabled = v;
                });
              },
              title: const Text("Notifications"),
              secondary: const Icon(Icons.notifications),
            ),
          ),

          const SizedBox(height: 25),

          // 🔹 ABOUT
          _sectionTitle("About"),
          _settingsTile(
            icon: Icons.info_outline,
            title: "About CrySense AI",
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: "CrySense AI",
                applicationVersion: "1.0.0",
                applicationLegalese: "© 2026 CrySense",
              );
            },
          ),

          const SizedBox(height: 35),

          // 🔹 ACCOUNT
          _sectionTitle("Account"),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.redAccent,
              ),
              title: const Text(
                "Logout",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.redAccent,
              ),
              onTap: _logout,
            ),
          ),
        ],
      ),
    );
  }

  // ================= COMMON WIDGETS =================

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF6A4BBC)),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF5B3FA6),
        ),
      ),
    );
  }
}
