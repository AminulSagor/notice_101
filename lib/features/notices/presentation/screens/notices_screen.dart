import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../controllers/notice_filter.dart';
import '../controllers/notices_controller.dart';
import '../widgets/debug_switches_sheet.dart';
import '../widgets/notice_actions.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_category_icon.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notice_skeleton_list.dart';
import '../widgets/notice_state_view.dart';

/// The whole app: one screen with loading, empty, error and list states.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesControllerProvider);
    final hasNotices = notices.value?.isNotEmpty ?? false;
    final actions = NoticeActions(ref, ScaffoldMessenger.of(context));

    final Widget body;
    if (notices.isLoading && !notices.hasValue) {
      body = const NoticeSkeletonList();
    } else if (notices.hasValue) {
      body = hasNotices
          ? _NoticeList(actions: actions)
          : RefreshIndicator(
              onRefresh: actions.refresh,
              child: const _EmptyView(),
            );
    } else {
      body = RefreshIndicator(
        onRefresh: actions.retryLoad,
        child: _ErrorView(onRetry: actions.retryLoad),
      );
    }

    return Scaffold(
      appBar: AppBar(
        // The header matches the design: title and "Mark all read". Debug
        // builds add a bug icon for the fail switches. Long-press the title
        // for language.
        title: Semantics(
          onLongPressHint: 'actions.moreOptions'.tr(),
          child: GestureDetector(
            onLongPress: () => DebugSwitchesSheet.show(context),
            child: Text('app.title'.tr()),
          ),
        ),
        actions: [
          if (hasNotices) _MarkAllReadButton(actions: actions),
          if (kDebugMode)
            IconButton(
              tooltip: 'actions.debugMenu'.tr(),
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => DebugSwitchesSheet.show(context),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (hasNotices) const NoticeFilterBar(),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _MarkAllReadButton extends ConsumerWidget {
  const _MarkAllReadButton({required this.actions});

  final NoticeActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Disabled at zero, which also swallows a quick second tap.
    final unread = ref.watch(unreadCountProvider);
    final colors = context.colors;
    return TextButton(
      onPressed: unread == 0 ? null : actions.markAllRead,
      style: TextButton.styleFrom(
        // No side padding so the label lines up with the cards' edge.
        padding: EdgeInsets.zero,
        minimumSize: const Size(48, 48),
        foregroundColor: colors.primary,
        textStyle: context.textStyles.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text('actions.markAllRead'.tr()),
    );
  }
}

class _NoticeList extends ConsumerWidget {
  const _NoticeList({required this.actions});

  final NoticeActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final visible = ref.watch(visibleNoticesProvider);
    final expandedId = ref.watch(expandedNoticeProvider);
    final filter = ref.watch(selectedNoticeFilterProvider);

    return RefreshIndicator(
      onRefresh: actions.refresh,
      child: visible.isEmpty
          ? _FilteredEmptyView(filter: filter)
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                spacing.lg,
                0,
                spacing.lg,
                spacing.xl,
              ),
              itemCount: visible.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: spacing.sm + spacing.xxs),
              itemBuilder: (context, index) {
                final notice = visible[index];
                return _SwipeToToggle(
                  notice: notice,
                  onToggle: () => actions.toggleBySwipe(notice),
                  child: NoticeCard(
                    notice: notice,
                    expanded: notice.id == expandedId,
                    onTap: () => actions.open(notice),
                    onLinkTap: actions.copyLink,
                  ),
                );
              },
            ),
    );
  }
}

/// Bonus: swipe either way to flip read / unread. The card never leaves
/// the list; the snackbar offers Undo.
class _SwipeToToggle extends StatelessWidget {
  const _SwipeToToggle({
    required this.notice,
    required this.onToggle,
    required this.child,
  });

  final Notice notice;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final label = notice.isRead
        ? 'actions.markUnread'.tr()
        : 'actions.markRead'.tr();
    final icon = notice.isRead
        ? Icons.mark_email_unread_outlined
        : Icons.mark_email_read_outlined;

    Widget background(AlignmentGeometry alignment) => Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: spacing.lg),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: colors.primary),
          SizedBox(width: spacing.sm),
          Text(
            label,
            style: context.textStyles.labelLarge?.copyWith(
              color: colors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );

    return Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: label): onToggle},
      child: Dismissible(
        key: ValueKey('swipe-${notice.id}'),
        background: background(AlignmentDirectional.centerStart),
        secondaryBackground: background(AlignmentDirectional.centerEnd),
        confirmDismiss: (_) async {
          onToggle();
          return false;
        },
        child: child,
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return NoticeStateView(
      // Same megaphone as the Exams cards, as in the Empty wireframe.
      artwork: NoticeGlyph(
        category: NoticeCategory.exams,
        size: spacing.xxl + spacing.lg,
      ),
      title: 'states.emptyTitle'.tr(),
      message: 'states.emptyMessage'.tr(),
      haloColor: context.noticeColors.emptyHalo,
    );
  }
}

class _FilteredEmptyView extends StatelessWidget {
  const _FilteredEmptyView({required this.filter});

  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) {
    final caughtUp = filter is UnreadNoticesFilter;
    return NoticeStateView(
      icon: caughtUp ? Icons.done_all_rounded : Icons.inbox_outlined,
      title: caughtUp
          ? 'states.caughtUpTitle'.tr()
          : 'states.categoryEmptyTitle'.tr(),
      message: caughtUp
          ? 'states.caughtUpMessage'.tr()
          : 'states.categoryEmptyMessage'.tr(),
      haloColor: context.noticeColors.emptyHalo,
      iconColor: context.colors.primary,
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return NoticeStateView(
      icon: Icons.warning_amber_rounded,
      title: 'states.errorTitle'.tr(),
      message: 'states.errorMessage'.tr(),
      // Coral (#E5484D, the theme's error colour) on a soft coral circle.
      haloColor: context.noticeColors.errorHalo,
      iconColor: context.colors.error,
      actionLabel: 'actions.retry'.tr(),
      onAction: onRetry,
    );
  }
}
