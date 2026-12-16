import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Shared layout for the empty, all-caught-up and error states.
///
/// It fills the space and scrolls, so pull to refresh still works.
class NoticeStateView extends StatelessWidget {
  const NoticeStateView({
    super.key,
    this.icon,
    this.iconColor,
    this.artwork,
    required this.title,
    required this.message,
    required this.haloColor,
    this.actionLabel,
    this.onAction,
  });

  /// Either [icon] (tinted with [iconColor]) or a ready-made [artwork].
  final IconData? icon;
  final Color? iconColor;
  final Widget? artwork;
  final String title;
  final String message;
  final Color haloColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final text = context.textStyles;
    final halo = spacing.xxl * 2 + spacing.xl;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(spacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: halo,
                    height: halo,
                    decoration: BoxDecoration(
                      color: haloColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child:
                        artwork ??
                        Icon(
                          icon,
                          size: spacing.xxl + spacing.sm,
                          color: iconColor,
                        ),
                  ),
                  SizedBox(height: spacing.lg),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (actionLabel != null && onAction != null) ...[
                    SizedBox(height: spacing.lg),
                    FilledButton(
                      onPressed: onAction,
                      child: Text(actionLabel!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
