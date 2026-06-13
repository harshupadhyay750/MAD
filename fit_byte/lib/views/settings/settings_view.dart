import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../auth/login_view.dart';
import '../bmi/bmi_calculator_view.dart';
import 'profile_view.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _buildProfileHeader(
            user?.name ?? 'User', 
            user?.email ?? 'No email',
            context
          ),
          const SizedBox(height: 24),
          
          _buildSectionHeader('Health Tools'),
          _buildSettingsTile(
            Icons.calculate_outlined, 
            'BMI Calculator', 
            () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BMICalculatorView())),
            color: Colors.orange,
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader('Preferences'),
          _buildSettingsTile(
            Icons.dark_mode_outlined, 
            'Dark Mode', 
            () {}, 
            trailing: Switch(
              value: themeMode == ThemeMode.dark, 
              onChanged: (v) => ref.read(themeModeProvider.notifier).toggleTheme(v),
            ),
          ),
          _buildSettingsTile(
            Icons.language_outlined, 
            'Language', 
            () => _showLanguageDialog(context, ref), 
            trailing: Text(language, style: const TextStyle(color: Colors.grey)),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader('Account'),
          _buildSettingsTile(
            Icons.person_outline, 
            'Detailed Profile', 
            () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileView())),
            color: Colors.blue,
          ),
          _buildSettingsTile(Icons.notifications_outlined, 'Notifications', () {}),
          _buildSettingsTile(Icons.help_outline, 'Help & Support', () {}),
          
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton(
              onPressed: () async {
                await ref.read(authRepositoryProvider).signOut();
                await ref.read(userProvider.notifier).clearUser();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginView()),
                    (route) => false,
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.all(16),
              ),
              child: const Text('Logout'),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(String name, String email, BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileView())),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(email, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 8),
          const Text('View Public Profile', style: TextStyle(color: Colors.blue, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, VoidCallback onTap, {Widget? trailing, Color? color}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (color ?? Colors.blue).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color ?? Colors.blue, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Hindi', 'Spanish', 'French'].map((lang) => ListTile(
            title: Text(lang),
            onTap: () {
              ref.read(languageProvider.notifier).state = lang;
              Navigator.pop(context);
            },
          )).toList(),
        ),
      ),
    );
  }
}
