import 'package:dio/dio.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_exception.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_local_data_source.dart';
import '../datasources/notice_remote_data_source.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticeRemoteDataSource remote,
    required NoticeLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;

  /// Ids from the last load, so "mark all read" can save them all locally.
  Set<String> _knownIds = {};

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) {
    return _guard(() async {
      final response = await _remote.getNotices(unreadOnly: unreadOnly);
      final saved = _local.readFlags();
      final notices =
          response.notices
              .map((dto) => dto.toEntity(isReadOverride: saved[dto.id]))
              .where((n) => !unreadOnly || !n.isRead)
              .toList()
            ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      if (!unreadOnly) _knownIds = {for (final n in notices) n.id};
      return notices;
    });
  }

  @override
  Future<void> markAsRead(String id) {
    return _guard(() async {
      await _remote.markAsRead(id);
      await _local.saveReadFlags({id: true});
    });
  }

  @override
  Future<void> markAsUnread(String id) {
    return _guard(() async {
      await _remote.markAsUnread(id);
      await _local.saveReadFlags({id: false});
    });
  }

  @override
  Future<int> markAllAsRead() {
    return _guard(() async {
      final updated = await _remote.markAllAsRead();
      await _local.saveReadFlags({for (final id in _knownIds) id: true});
      return updated;
    });
  }

  @override
  Future<void> resetReadState() {
    return _guard(() async {
      await _local.clear();
      await _remote.resetMockServer();
    });
  }

  /// Turns every failure into a [NoticeException] so no raw Dio error
  /// reaches the UI.
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      throw NoticeException(_kindOf(e), e);
    } on NoticeException {
      rethrow;
    } catch (e) {
      throw NoticeException(NoticeErrorKind.unknown, e);
    }
  }

  NoticeErrorKind _kindOf(DioException e) => switch (e.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => NoticeErrorKind.offline,
    DioExceptionType.badResponse => NoticeErrorKind.server,
    _ => NoticeErrorKind.unknown,
  };
}
