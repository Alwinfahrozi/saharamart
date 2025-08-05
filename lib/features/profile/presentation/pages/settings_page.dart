// ================================
// lib/features/profile/presentation/pages/settings_page.dart
// ================================
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/profile_menu_item.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSettingsSection(
              context,
              'Notifikasi',
              [
                ProfileMenuItem(
                  icon: Icons.notifications_outlined,
                  title: 'Push Notifications',
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {},
                  ),
                ),
                ProfileMenuItem(
                  icon: Icons.email_outlined,
                  title: 'Email Notifications',
                  trailing: Switch(
                    value: false,
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _buildSettingsSection(
              context,
              'Keamanan',
              [
                ProfileMenuItem(
                  icon: Icons.lock_outline,
                  title: 'Ubah Password',
                  onTap: () {
                    // Navigate to change password
                  },
                ),
                ProfileMenuItem(
                  icon: Icons.fingerprint,
                  title: 'Biometric Login',
                  trailing: Switch(
                    value: false,
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _buildSettingsSection(
              context,
              'Aplikasi',
              [
                ProfileMenuItem(
                  icon: Icons.language,
                  title: 'Bahasa',
                  subtitle: 'Indonesia',
                  onTap: () {
                    // Show language selection
                  },
                ),
                ProfileMenuItem(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  trailing: Switch(
                    value: false,
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(
      BuildContext context,
      String title,
      List<ProfileMenuItem> items,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.neutralWhite,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: items
                .asMap()
                .entries
                .map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  if (index > 0) const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: item,
                  ),
                ],
              );
            })
                .toList(),
          ),
        ),
      ],
    );
  }
}