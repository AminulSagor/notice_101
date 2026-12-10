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

@riverpod
class SelectedNoticeFilter extends _$SelectedNoticeFilter {
  @override
  NoticeFilter build() => const NoticeFilter.all();

  void select(NoticeFilter filter) => state = filter;
}

/// The id of the card opened in place, or null. One open at a time.
@riverpod
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() => null;

  void toggle(String id) => state = state == id ? null : id;

  void collapse() => state = null;
}
