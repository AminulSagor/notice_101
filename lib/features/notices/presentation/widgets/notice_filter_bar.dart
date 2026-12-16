import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/relative_time.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice_category.dart';
import '../controllers/notice_filter.dart';
import '../controllers/notices_controller.dart';

/// All / Unread (with the unread count badge) / Exams / Classes, as in the
/// design. General notices show under All.
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  static final List<NoticeFilter> _filters = [
    const NoticeFilter.all(),
    const NoticeFilter.unread(),
    const NoticeFilter.category(NoticeCategory.exams),
    const NoticeFilter.category(NoticeCategory.classes),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final selected = ref.watch(selectedNoticeFilterProvider);
    final unread = ref.watch(unreadCountProvider);

    return Semantics(
      container: true,
      label: 'filters.label'.tr(),
      child: Padding(
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.md),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final filter in _filters)
                _FilterChip(
                  filter: filter,
                  isSelected: filter == selected,
                  unreadCount: filter is UnreadNoticesFilter ? unread : null,
                  onSelected: () {
                    ref.read(expandedNoticeProvider.notifier).collapse();
                    ref
                        .read(selectedNoticeFilterProvider.notifier)
                        .select(filter);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.filter,
    required this.isSelected,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter filter;
  final bool isSelected;

  /// Set on the Unread chip only; drawn as a small count badge.
  final int? unreadCount;
  final VoidCallback onSelected;

  String get _labelKey => switch (filter) {
    AllNoticesFilter() => 'filters.all',
    UnreadNoticesFilter() => 'filters.unread',
    CategoryNoticesFilter(:final category) => category.labelKey,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final count = unreadCount ?? 0;
    return ChoiceChip(
      selected: isSelected,
      onSelected: (_) => onSelected(),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_labelKey.tr()),
          if (count > 0) ...[
            SizedBox(width: spacing.xs + spacing.xxs / 2),
            _CountBadge(count: count, inverted: isSelected),
          ],
        ],
      ),
      visualDensity: const VisualDensity(vertical: -4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(
        color: isSelected ? colors.primary : context.noticeColors.chipBorder,
      ),
      labelStyle: context.textStyles.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.2,
        color: isSelected ? colors.onPrimary : colors.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}

/// Unread count on the Unread chip. It counts down the moment a notice is
/// opened, because the count is derived from the optimistic list.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.inverted});

  final int count;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final digits = localizeDigits('$count', context.locale);
    return Semantics(
      label: 'notice.unreadCount'.tr(args: [digits]),
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        // Small round badge, a bit shorter than the label, so the chip keeps
        // its size. Cyan on pale mist; white with cyan when the chip is picked.
        child: Container(
          key: ValueKey(count),
          height: spacing.lg + spacing.xxs / 2,
          constraints: BoxConstraints(minWidth: spacing.lg + spacing.xxs / 2),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.xs + spacing.xxs / 2,
          ),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: inverted ? colors.onPrimary : colors.primaryContainer,
          ),
          child: Text(
            digits,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            style: context.textStyles.labelSmall?.copyWith(
              fontSize: 11,
              height: 1,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
