import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';

/// Small status / category chip. Tinted flat background (14% alpha), 12px
/// semibold label — replaces the old 9–10px micro badges.
class AppBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  /// Slightly tighter padding for inline use inside list rows.
  final bool compact;

  const AppBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadius.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
