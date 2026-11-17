import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

/// Encryption posture and app information. Read-only by design.
class AboutSettingsPage extends StatelessWidget {
  const AboutSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Security & Storage')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        children: [
          AppSection(
            icon: Icons.shield_outlined,
            iconColor: AppColors.success,
            title: 'Encrypted storage',
            subtitle: 'How Moondyne protects band data on this device.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SecurityRow(
                  icon: Icons.storage_outlined,
                  title: 'Database',
                  detail: 'Drift with SQLCipher AES-256 encryption.',
                ),
                const SizedBox(height: AppSpacing.lg),
                _SecurityRow(
                  icon: Icons.key_outlined,
                  title: 'Keys & secrets',
                  detail: 'Hardware-backed keystore via flutter_secure_storage.',
                ),
                const SizedBox(height: AppSpacing.lg),
                _SecurityRow(
                  icon: Icons.lock_outline,
                  title: 'Network',
                  detail: 'Secure WebSocket & HTTPS token authentication.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          AppSection(
            icon: Icons.info_outline,
            title: 'About',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppConstants.appName, style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('Stage & Rehearsal Companion', style: textTheme.bodySmall),
                const SizedBox(height: AppSpacing.md),
                Text('Version 1.0.0', style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SecurityRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _SecurityRow({required this.icon, required this.title, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(detail, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
