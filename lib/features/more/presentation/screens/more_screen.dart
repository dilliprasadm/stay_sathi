import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  void _showMockDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg))),
        title: Text(title, style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text(content, style: AppTypography.bodyLg.copyWith(height: 1.4)),
        ),
        actions: [
          TextButton(
            child: const Text('Close'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showNotification(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'More Options',
          style: AppTypography.titleLg.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(
          left: AppSpacing.marginMobile,
          right: AppSpacing.marginMobile,
          top: AppSpacing.sm,
          bottom: 110.0,
        ),
        children: [
          // Profile Card
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.xl)),
              border: Border.all(color: AppColors.surfaceContainer),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primaryContainer,
                  child: const Icon(Icons.person, color: AppColors.primary, size: 32),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilgrim Visitor',
                        style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'visitor@staysathi.in',
                        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Quick admin access card
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.md))),
            tileColor: AppColors.secondary.withValues(alpha: 0.08),
            leading: const Icon(Icons.admin_panel_settings_outlined, color: AppColors.secondary),
            title: Text(
              'Admin Dashboard',
              style: AppTypography.titleSm.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
              ),
            ),
            subtitle: const Text('Manage accommodations, approve details, review reports'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.secondary),
            onTap: () => context.push('/admin'),
          ),
          const SizedBox(height: AppSpacing.md),

          // Menu Items
          _buildMenuSection('General', [
            _buildMenuItem(
              icon: Icons.info_outline,
              title: 'About StaySathi',
              onTap: () => _showMockDialog(
                context,
                'About StaySathi',
                'StaySathi is a clean directory platform dedicated to helping pilgrims, students, and travelers find affordable and free stays (Dharamshalas, Temple Stays, Ashrams, and Dormitories) across India.\n\nOur mission is to increase access to spiritual and pocket-friendly travel destinations by keeping data verified and accurate through admin reviews and community submissions.',
              ),
            ),
            _buildMenuItem(
              icon: Icons.support_agent,
              title: 'Contact Support',
              onTap: () => _showNotification(context, 'Support email copied: support@staysathi.in'),
            ),
            _buildMenuItem(
              icon: Icons.language,
              title: 'App Language',
              subtitle: 'English',
              onTap: () => _showNotification(context, 'Only English is supported in Version 1.0.0'),
            ),
          ]),

          _buildMenuSection('Legal & Privacy', [
            _buildMenuItem(
              icon: Icons.help_outline,
              title: 'FAQs',
              onTap: () => _showMockDialog(
                context,
                'Frequently Asked Questions',
                'Q: Can I book rooms using this app?\nA: No, StaySathi is a discovery directory. We provide verified contact numbers and directions, but booking must be handled directly with the stay.\n\nQ: Are all stays free?\nA: No. Some stays (like Temple Stays or Ashrams) are free, while others charge a nominal management fee (INR 100 - 500).\n\nQ: How do I suggest a new stay?\nA: Community contributions will be activated in Version 2. Currently, please email listings to support@staysathi.in.',
              ),
            ),
            _buildMenuItem(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () => _showMockDialog(
                context,
                'Privacy Policy',
                'We value your privacy. StaySathi does not track your personal activities or share user profile data. Your bookmarks and local search settings are saved locally on your device.',
              ),
            ),
            _buildMenuItem(
              icon: Icons.description_outlined,
              title: 'Terms of Service',
              onTap: () => _showMockDialog(
                context,
                'Terms of Service',
                'All accommodation details displayed in the app are for informational purposes only. StaySathi does not guarantee booking availability, pricing adjustments, or check-in terms at local stays.',
              ),
            ),
          ]),

          _buildMenuSection('Feedback', [
            _buildMenuItem(
              icon: Icons.star_outline,
              title: 'Rate App',
              onTap: () => _showNotification(context, 'Opening Play Store / App Store mock page...'),
            ),
            _buildMenuItem(
              icon: Icons.share_outlined,
              title: 'Share App',
              onTap: () => _showNotification(context, 'App share link copied!'),
            ),
          ]),

          // Version label
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Column(
              children: [
                Text(
                  'StaySathi Mobile',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Version 1.0.0 (MVP)',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 16, bottom: 8),
          child: Text(
            title,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Material(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
              border: Border.all(color: AppColors.surfaceContainer),
            ),
            child: Column(
              children: List.generate(items.length, (index) {
                final isLast = index == items.length - 1;
                if (isLast) return items[index];
                return Column(
                  children: [
                    items[index],
                    const Divider(height: 1, indent: 56),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.onSurfaceVariant),
      title: Text(title, style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle, style: AppTypography.bodySm) : null,
      trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.onSurfaceVariant),
      onTap: onTap,
    );
  }
}
