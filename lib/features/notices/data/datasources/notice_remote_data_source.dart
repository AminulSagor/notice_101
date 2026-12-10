import 'package:dio/dio.dart';

import '../models/notice_dto.dart';

class NoticeRemoteDataSource {
  const NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NoticeListResponseDto> getNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticeListResponseDto.fromJson(response.data!);
  }

  Future<void> markAsRead(String id) => _dio.post<void>('/notices/$id/read');

  Future<void> markAsUnread(String id) =>
      _dio.post<void>('/notices/$id/unread');

  Future<int> markAllAsRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return (response.data!['updated'] as num).toInt();
  }

  Future<void> resetMockServer() => _dio.post<void>('/debug/reset');
}
