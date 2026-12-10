import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import 'notice_filter.dart';

part 'notices_controller.g.dart';

/// What happened to an optimistic save, so the UI can react kindly.
enum SaveResult {
  /// Saved on the server and on the device.
  saved,

  /// Nothing to do: already in that state, or a save is in flight.
  skipped,

  /// The save failed and the change was rolled back.
  rolledBack,
}

@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  /// Ids with a save in flight. Guards against double taps.
  final Set<String> _saving = {};
  bool _savingAll = false;

  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<List<Notice>> build() =>
      ref.watch(noticeRepositoryProvider).fetchNotices();

  /// Full reload from the error state: shows skeletons again.
  void retry() => ref.invalidateSelf();

  /// Pull to refresh: keeps the current list on screen while loading and
  /// keeps it if the refresh fails. Returns false on failure.
  Future<bool> refresh() async {
    if (!state.hasValue) {
      retry();
      return true;
    }
    try {
      final fresh = await _repository.fetchNotices();
      if (!ref.mounted) return false;
      state = AsyncData(fresh);
      return true;
    } on Exception {
      return false;
    }
  }

  /// Optimistic: the notice flips at once, the save runs after, and a
  /// failed save flips it back.
  Future<SaveResult> markAsRead(String id) =>
      _setReadOptimistically(id, isRead: true);

  Future<SaveResult> markAsUnread(String id) =>
      _setReadOptimistically(id, isRead: false);

  Future<SaveResult> markAllAsRead() async {
    final notices = state.value;
    if (notices == null || _savingAll) return SaveResult.skipped;
    final changed = {
      for (final n in notices)
        if (!n.isRead && !_saving.contains(n.id)) n.id,
    };
    if (changed.isEmpty) return SaveResult.skipped;

    _savingAll = true;
    _saving.addAll(changed);
    _apply(changed, isRead: true);
    try {
      await _repository.markAllAsRead();
      return SaveResult.saved;
    } on Exception {
      _apply(changed, isRead: false);
      return SaveResult.rolledBack;
    } finally {
      _savingAll = false;
      _saving.removeAll(changed);
    }
  }

  Future<SaveResult> _setReadOptimistically(
    String id, {
    required bool isRead,
  }) async {
    final notice = state.value?.where((n) => n.id == id).firstOrNull;
    if (notice == null || notice.isRead == isRead || _saving.contains(id)) {
      return SaveResult.skipped;
    }

    _saving.add(id);
    _apply({id}, isRead: isRead);
    try {
      if (isRead) {
        await _repository.markAsRead(id);
      } else {
        await _repository.markAsUnread(id);
      }
      return SaveResult.saved;
    } on Exception {
      _apply({id}, isRead: !isRead);
      return SaveResult.rolledBack;
    } finally {
      _saving.remove(id);
    }
  }

  void _apply(Set<String> ids, {required bool isRead}) {
    final current = state.value;
    if (current == null || !ref.mounted) return;
    state = AsyncData([
      for (final n in current)
        ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
    ]);
  }

  /// Debug only: forget saved flags, reset the mock API, reload.
  Future<void> resetReadState() async {
    try {
      await _repository.resetReadState();
    } on Exception {
      // Reload anyway; the error state explains any failure.
    }
    if (ref.mounted) retry();
  }
}

/// Counts down the moment a notice is opened.
@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value ?? const [];
  return notices.where((n) => !n.isRead).length;
}

/// The list after the selected chip is applied.
@riverpod
List<Notice> visibleNotices(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value ?? const [];
  final filter = ref.watch(selectedNoticeFilterProvider);
  final expandedId = ref.watch(expandedNoticeProvider);
  return notices
      .where((n) => filter.matches(n, keepVisibleId: expandedId))
      .toList();
}
