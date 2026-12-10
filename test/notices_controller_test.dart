import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notice_exception.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  final List<Notice> notices;
  bool failSaves = false;
  int saveCalls = 0;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async =>
      notices.where((n) => !unreadOnly || !n.isRead).toList();

  @override
  Future<void> markAsRead(String id) => _save();

  @override
  Future<void> markAsUnread(String id) => _save();

  @override
  Future<int> markAllAsRead() async {
    await _save();
    return 0;
  }

  @override
  Future<void> resetReadState() async {}

  Future<void> _save() async {
    saveCalls++;
    await Future<void>.delayed(Duration.zero);
    if (failSaves) throw const NoticeException(NoticeErrorKind.server);
  }
}

Notice _notice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body',
  bodyBn: 'বিবরণ',
  publishedAt: DateTime(2026, 1, 15),
  isRead: isRead,
);

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = FakeNoticeRepository([_notice('a'), _notice('b')]);
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    await container.read(noticesControllerProvider.future);
  });

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);

  test('mark as read is optimistic and the count drops at once', () async {
    final pending = controller().markAsRead('a');
    expect(container.read(unreadCountProvider), 1);
    expect(await pending, SaveResult.saved);
    expect(container.read(unreadCountProvider), 1);
  });

  test('a failed save rolls the notice back to unread', () async {
    repository.failSaves = true;
    final pending = controller().markAsRead('a');
    expect(container.read(unreadCountProvider), 1);
    expect(await pending, SaveResult.rolledBack);
    expect(container.read(unreadCountProvider), 2);
  });

  test('a double tap sends only one save', () async {
    final first = controller().markAsRead('a');
    final second = controller().markAsRead('a');
    expect(await second, SaveResult.skipped);
    await first;
    expect(repository.saveCalls, 1);
  });

  test('mark all read rolls back every notice on failure', () async {
    repository.failSaves = true;
    final pending = controller().markAllAsRead();
    expect(container.read(unreadCountProvider), 0);
    expect(await pending, SaveResult.rolledBack);
    expect(container.read(unreadCountProvider), 2);
  });
}
