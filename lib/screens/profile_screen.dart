import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:safetrack_app/theme_controller.dart';
import 'package:safetrack_app/auth_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAppBar(context),
              const SizedBox(height: 32),
              _buildProfileHeader(isDark),
              const SizedBox(height: 32),
              _buildStatsRow(isDark),
              const SizedBox(height: 32),
              _buildSectionTitle('Account Settings'),
              const SizedBox(height: 16),
              _buildMenuCard(isDark, [
                _buildMenuItem(LucideIcons.user, 'Personal Information', 'Name, Email, Height, Weight'),
                ListenableBuilder(
                  listenable: themeController,
                  builder: (context, child) {
                    return _buildThemeToggle(isDark);
                  },
                ),
                _buildMenuItem(LucideIcons.bell, 'Notifications', 'Alerts, Reminders, Weekly Reports'),
                _buildMenuItem(LucideIcons.shield, 'Privacy & Security', 'Data Sharing, App Lock'),
              ]),
              const SizedBox(height: 32),
              _buildSectionTitle('Health Metrics'),
              const SizedBox(height: 16),
              _buildMenuCard(isDark, [
                _buildMenuItem(LucideIcons.heart, 'Vitals History', 'Detailed logs and trends'),
                _buildMenuItem(LucideIcons.clipboardList, 'Medical Records', 'Appointments, Prescriptions'),
                _buildMenuItem(LucideIcons.users, 'Emergency Contacts', 'Manage trusted contacts'),
              ]),
              const SizedBox(height: 32),
              _buildLogoutButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return FadeInDown(
      duration: const Duration(milliseconds: 500),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Profile',
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(LucideIcons.settings, color: Colors.blueAccent),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(bool isDark) {
    return FadeIn(
      duration: const Duration(milliseconds: 800),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.blueAccent, Colors.purpleAccent.shade400],
                  ),
                ),
                child: const CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.blueAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.camera, color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  authController.userName ?? 'John Doe',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  authController.userEmail ?? 'john.doe@example.com',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha(40),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.withAlpha(100)),
                  ),
                  child: const Text(
                    'Recovering Well',
                    style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isDark) {
    return FadeInUp(
      delay: const Duration(milliseconds: 200),
      child: Row(
        children: [
          Expanded(child: _buildStatItem('72k', 'Steps', LucideIcons.footprints, Colors.orange)),
          const SizedBox(width: 16),
          Expanded(child: _buildStatItem('12', 'Logs', LucideIcons.fileText, Colors.blueAccent)),
          const SizedBox(width: 16),
          Expanded(child: _buildStatItem('85%', 'Health', LucideIcons.activity, Colors.redAccent)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: color.withAlpha(15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(30)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMenuCard(bool isDark, List<Widget> items) {
    return FadeInUp(
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(children: items),
      ),
    );
  }

  Widget _buildThemeToggle(bool isDark) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          isDark ? LucideIcons.moon : LucideIcons.sun,
          color: Colors.blueAccent,
          size: 22,
        ),
      ),
      title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(
        isDark ? 'Currently using dark theme' : 'Currently using light theme',
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      trailing: Switch(
        value: themeController.isDarkMode,
        activeColor: Colors.blueAccent,
        onChanged: (value) {
          themeController.toggleTheme(value);
        },
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.grey.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.blueAccent, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      trailing: const Icon(LucideIcons.chevronRight, color: Colors.grey, size: 18),
      onTap: () {},
    );
  }

  Widget _buildLogoutButton() {
    return FadeInUp(
      delay: const Duration(milliseconds: 400),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton(
          onPressed: () => authController.logout(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.withAlpha(20),
            foregroundColor: Colors.red,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.red.withAlpha(50)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.logOut),
              const SizedBox(width: 12),
              Text(
                'Logout',
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
