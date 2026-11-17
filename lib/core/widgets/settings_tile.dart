import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/design_tokens.dart';

/// Navigation row for the Settings hub: icon, title, one-line summary of the
/// current value, and a chevron. Groups of these live inside [SettingsGroup].
class SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingsTile({
    super.key,
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 4),
      leading: Icon(icon, size: 22, color: iconColor ?? AppColors.textSecondary),
      title: Text(title, style: Theme.of(context).textTheme.titleSmall),
      subtitle: subtitle == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ),
      trailing: trailing ??
          (onTap != null
              ? const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted)
              : null),
    );
  }
}

/// A card containing a vertical list of [SettingsTile]s separated by hairline
/// dividers, with an optional overline group label above it.
class SettingsGroup extends StatelessWidget {
  final String? label;
  final List<Widget> tiles;

  const SettingsGroup({super.key, this.label, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < tiles.length; i++) {
      children.add(tiles[i]);
      if (i < tiles.length - 1) {
        children.add(const Divider(height: 1, indent: AppSpacing.lg, endIndent: AppSpacing.lg));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm),
            child: Text(label!.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
          ),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }
}
