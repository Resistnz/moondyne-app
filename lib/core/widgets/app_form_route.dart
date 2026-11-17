import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/design_tokens.dart';

/// Whether the current window is phone-sized. Form fields should stack in a
/// single column below this width; two-column rows are only allowed above it.
bool isCompactWidth(BuildContext context) => MediaQuery.sizeOf(context).width < 600;

/// Responsive form presentation.
///
/// On phones (< 600px wide) the form opens as a full-screen page with a real
/// app bar, scrollable body and pinned action bar — every field gets the full
/// width of the screen. On tablets / desktop it opens as a centred dialog
/// capped at 560px.
///
/// Usage:
/// ```dart
/// final result = await AppFormRoute.show<MyResult>(
///   context: context,
///   title: 'Generate Tax Invoice',
///   subtitle: 'Optional one-line explanation.',
///   actions: FormActions(primaryLabel: 'Save', onPrimary: _save),
///   child: MyFormFields(),
/// );
/// ```
class AppFormRoute {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? subtitle,
    required Widget child,
    Widget? actions,
  }) {
    if (isCompactWidth(context)) {
      return Navigator.of(context).push<T>(
        MaterialPageRoute<T>(
          fullscreenDialog: true,
          builder: (_) => _FormPage(
            title: title,
            subtitle: subtitle,
            actions: actions,
            child: child,
          ),
        ),
      );
    }
    return showDialog<T>(
      context: context,
      builder: (_) => _FormDialog(
        title: title,
        subtitle: subtitle,
        actions: actions,
        child: child,
      ),
    );
  }
}

class _FormPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? actions;
  final Widget child;

  const _FormPage({
    required this.title,
    this.subtitle,
    this.actions,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.md,
            AppSpacing.screen,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (subtitle != null) ...[
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              child,
            ],
          ),
        ),
      ),
      bottomNavigationBar: actions == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.md,
                  AppSpacing.screen,
                  AppSpacing.lg,
                ),
                child: actions,
              ),
            ),
    );
  }
}

class _FormDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? actions;
  final Widget child;

  const _FormDialog({
    required this.title,
    this.subtitle,
    this.actions,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = math.min(760.0, MediaQuery.sizeOf(context).height * 0.86);
    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 22),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
              const SizedBox(height: AppSpacing.lg),
              Flexible(
                child: SingleChildScrollView(child: child),
              ),
              if (actions != null) ...[
                const SizedBox(height: AppSpacing.xl),
                actions!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Standard form action bar: a quiet Cancel plus a full-width primary action.
/// Pass [busy] to show an inline spinner and disable both buttons.
class FormActions extends StatelessWidget {
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final IconData? primaryIcon;
  final bool busy;
  final String busyLabel;
  final String cancelLabel;
  final VoidCallback? onCancel;

  /// Optional leading destructive action (e.g. Delete).
  final Widget? extra;

  const FormActions({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryIcon,
    this.busy = false,
    this.busyLabel = 'Working…',
    this.cancelLabel = 'Cancel',
    this.onCancel,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (extra != null) ...[extra!, const SizedBox(width: AppSpacing.sm)],
        TextButton(
          onPressed: busy ? null : (onCancel ?? () => Navigator.pop(context)),
          child: Text(cancelLabel),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FilledButton.icon(
            onPressed: busy ? null : onPrimary,
            icon: busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : (primaryIcon != null ? Icon(primaryIcon, size: 18) : const SizedBox.shrink()),
            label: Text(busy ? busyLabel : primaryLabel),
          ),
        ),
      ],
    );
  }
}

/// Read-only summary row used to show persisted settings inside a form
/// (e.g. band name + ABN on the invoice screen) with a link to edit them in
/// the one place they live — Settings.
class SettingsSummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? editLabel;
  final VoidCallback? onEdit;

  const SettingsSummaryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.editLabel = 'Edit in Settings',
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (onEdit != null)
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
              ),
              child: Text(editLabel!, style: const TextStyle(fontSize: 13)),
            ),
        ],
      ),
    );
  }
}
