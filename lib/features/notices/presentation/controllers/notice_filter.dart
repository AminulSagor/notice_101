import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';

part 'notice_filter.freezed.dart';
part 'notice_filter.g.dart';

/// One chip is selected at a time: All, Unread, or a category.
@freezed
sealed class NoticeFilter with _$NoticeFilter {
  const NoticeFilter._();

  const factory NoticeFilter.all() = AllNoticesFilter;
  const factory NoticeFilter.unread() = UnreadNoticesFilter;
  const factory NoticeFilter.category(NoticeCategory category) =
      CategoryNoticesFilter;

  /// [keepVisibleId] is the notice open right now. In the Unread view it
  /// stays on screen after it is marked read, so it does not vanish while
  /// the student is reading it.
  bool matches(Notice notice, {String? keepVisibleId}) => switch (this) {
    AllNoticesFilter() => true,
    UnreadNoticesFilter() => !notice.isRead || notice.id == keepVisibleId,
    CategoryNoticesFilter(:final category) => notice.category == category,
  };
}

/// Kept alive so the chosen chip survives a reload through the
/// loading or error state, when the chips are not on screen.
@Riverpod(keepAlive: true)
class SelectedNoticeFilter extends _$SelectedNoticeFilter {
  @override
  NoticeFilter build() => const NoticeFilter.all();

  void select(NoticeFilter filter) => state = filter;
}

/// The id of the card opened in place, or null. One open at a time.
@Riverpod(keepAlive: true)
class ExpandedNotice extends _$ExpandedNotice {
  /// A quick second tap would close the card it just opened.
  static const Duration _doubleTapWindow = Duration(milliseconds: 350);
  DateTime? _lastToggle;

  @override
  String? build() => null;

  /// Returns false when the tap was ignored as part of a double tap.
  bool toggle(String id) {
    final now = DateTime.now();
    final last = _lastToggle;
    if (last != null && now.difference(last) < _doubleTapWindow) return false;
    _lastToggle = now;
    state = state == id ? null : id;
    return true;
  }

  void collapse() => state = null;
}
