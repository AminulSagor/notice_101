import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../entities/notice.dart';

part 'notice_repository.g.dart';

/// What the presentation layer knows about notices. Implemented in the data
/// layer and wired in `main.dart`, so screens never import data code.
///
/// Every method throws a `NoticeException` on failure.
abstract interface class NoticeRepository {
  /// Newest first. Read flags already include the ones saved on device.
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  /// Marks every notice as read. Returns how many changed.
  Future<int> markAllAsRead();

  /// Debug only: forget saved read flags and reset the mock API.
  Future<void> resetReadState();
}

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError('noticeRepositoryProvider is overridden in main');
}
