import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/notice.dart';
import '../controllers/notice_filter.dart';
import '../controllers/notices_controller.dart';

/// User actions plus their feedback. Failures always end in a short,
/// translated snackbar with Retry, never a raw error.
class NoticeActions {
  NoticeActions(this._ref, this._messenger);

  final WidgetRef _ref;
  final ScaffoldMessengerState _messenger;

  NoticesController get _controller =>
      _ref.read(noticesControllerProvider.notifier);

  /// Opens the card in place and marks it read at once.
  void open(Notice notice) {
    final toggled = _ref
        .read(expandedNoticeProvider.notifier)
        .toggle(notice.id);
    if (toggled && !notice.isRead) markRead(notice.id);
  }

  /// Reload from the error view, by button or by pulling down.
  Future<void> retryLoad() async {
    _ref.read(noticesControllerProvider.notifier).retry();
  }

  Future<void> markRead(String id) async {
    final result = await _controller.markAsRead(id);
    if (result == SaveResult.rolledBack) {
      _show(
        'snackbar.markReadFailed'.tr(),
        actionLabel: 'actions.retry'.tr(),
        onAction: () => markRead(id),
      );
    }
  }

  Future<void> markUnread(String id) async {
    final result = await _controller.markAsUnread(id);
    if (result == SaveResult.rolledBack) {
      _show(
        'snackbar.markUnreadFailed'.tr(),
        actionLabel: 'actions.retry'.tr(),
        onAction: () => markUnread(id),
      );
    }
  }

  Future<void> markAllRead() async {
    final result = await _controller.markAllAsRead();
    if (result == SaveResult.rolledBack) {
      _show(
        'snackbar.markAllReadFailed'.tr(),
        actionLabel: 'actions.retry'.tr(),
        onAction: markAllRead,
      );
    }
  }

  /// Swipe flips read or unread. The snackbar with Undo shows straight
  /// away; if the save then fails it is replaced by the Retry snackbar.
  Future<void> toggleBySwipe(Notice notice) async {
    final wasRead = notice.isRead;
    final pending = wasRead
        ? _controller.markAsUnread(notice.id)
        : _controller.markAsRead(notice.id);

    _show(
      wasRead ? 'snackbar.markedUnread'.tr() : 'snackbar.markedRead'.tr(),
      actionLabel: 'actions.undo'.tr(),
      onAction: () => wasRead ? markRead(notice.id) : markUnread(notice.id),
    );

    if (await pending == SaveResult.rolledBack) {
      _show(
        wasRead
            ? 'snackbar.markUnreadFailed'.tr()
            : 'snackbar.markReadFailed'.tr(),
        actionLabel: 'actions.retry'.tr(),
        onAction: () => toggleBySwipe(notice),
      );
    }
  }

  Future<void> refresh() async {
    final ok = await _controller.refresh();
    if (!ok) _show('snackbar.refreshFailed'.tr());
  }

  Future<void> copyLink(String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    _show('notice.linkCopied'.tr());
  }

  void _show(String message, {String? actionLabel, VoidCallback? onAction}) {
    _messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: actionLabel == null || onAction == null
              ? null
              : SnackBarAction(label: actionLabel, onPressed: onAction),
        ),
      );
  }
}
