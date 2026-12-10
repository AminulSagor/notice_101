import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/relative_time.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice_category.dart';
import '../controllers/notice_filter.dart';
import '../controllers/notices_controller.dart';

/// All / Unread (with the unread count badge) / category chips.
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  static final List<NoticeFilter> _filters = [
    const NoticeFilter.all(),
    const NoticeFilter.unread(),
    for (final category in NoticeCategory.values)
      NoticeFilter.category(category),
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
                  unreadCount: filter is UnreadNoticesFilter ? unread : 0,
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
  final int unreadCount;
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
    return ChoiceChip(
      selected: isSelected,
      onSelected: (_) => onSelected(),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_labelKey.tr()),
          if (unreadCount > 0) ...[
            SizedBox(width: spacing.xs + spacing.xxs),
            _CountBadge(count: unreadCount, inverted: isSelected),
          ],
        ],
      ),
      labelStyle: context.textStyles.labelLarge?.copyWith(
        color: isSelected ? colors.onPrimary : colors.onSurface,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.inverted});

  final int count;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    return Semantics(
      label: 'notice.unreadCount'.tr(
        args: [localizeDigits('$count', context.locale)],
      ),
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Container(
          key: ValueKey(count),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.xs + spacing.xxs,
            vertical: spacing.xxs,
          ),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: inverted ? colors.onPrimary : colors.primary,
          ),
          child: Text(
            localizeDigits('$count', context.locale),
            style: context.textStyles.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: inverted ? colors.primary : colors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
