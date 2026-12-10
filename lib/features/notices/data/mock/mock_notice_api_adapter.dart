import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

/// A tiny fake server that plugs into Dio as its [HttpClientAdapter].
///
/// It answers from `assets/mock/notices.json` and keeps the read flags in
/// memory, so after a successful save the next `GET` returns the new state.
///
/// | Call                         | Answer                             |
/// |------------------------------|------------------------------------|
/// | GET  /notices                | 200 `{ server_time, notices }`     |
/// | GET  /notices?filter=unread  | 200, same shape, unread only       |
/// | POST /notices/{id}/read      | 200 `{ id, is_read: true }`        |
/// | POST /notices/{id}/unread    | 200 `{ id, is_read: false }`       |
/// | POST /notices/read-all       | 200 `{ updated: <count> }`         |
/// | POST /debug/reset            | 200, reloads the JSON file         |
///
/// There are no random errors. Failures come only from the debug switches
/// or from the device being offline.
class MockNoticeApiAdapter implements HttpClientAdapter {
  MockNoticeApiAdapter({
    required this.isOnline,
    required this.shouldFailLoad,
    required this.shouldFailSave,
    required this.answerEmpty,
    AssetBundle? bundle,
    DateTime Function()? clock,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 800),
  }) : _bundle = bundle ?? rootBundle,
       _clock = clock ?? DateTime.now;

  static const String assetPath = 'assets/mock/notices.json';

  final Future<bool> Function() isOnline;
  final bool Function() shouldFailLoad;
  final bool Function() shouldFailSave;
  final bool Function() answerEmpty;
  final Duration loadDelay;
  final Duration saveDelay;
  final AssetBundle _bundle;
  final DateTime Function() _clock;

  /// In-memory "database", keyed by notice id, in file order.
  Map<String, Map<String, dynamic>>? _db;
  DateTime? _anchor;

  static final RegExp _singleNotice = RegExp(
    r'^/notices/([^/]+)/(read|unread)$',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final method = options.method.toUpperCase();
    final path = options.uri.path;

    await Future<void>.delayed(method == 'GET' ? loadDelay : saveDelay);

    if (!await isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'The device is offline',
      );
    }

    await _ensureLoaded();

    if (method == 'GET' && path == '/notices') {
      return _getNotices(options.uri.queryParameters['filter']);
    }
    if (method == 'POST' && path == '/notices/read-all') {
      return _markAllRead();
    }
    final single = _singleNotice.firstMatch(path);
    if (method == 'POST' && single != null) {
      return _setRead(single.group(1)!, isRead: single.group(2) == 'read');
    }
    if (method == 'POST' && path == '/debug/reset') {
      _db = null;
      await _ensureLoaded();
      return _json(200, {'reset': true});
    }
    return _json(404, {'error': 'not_found'});
  }

  ResponseBody _getNotices(String? filter) {
    if (shouldFailLoad()) return _json(503, {'error': 'unavailable'});

    final now = _clock();
    // The JSON file is written around a fixed `anchor_time`. Shift every
    // date so the anchor lands on "now" and labels like "2 h ago" stay
    // believable whenever the app runs.
    final shift = now.difference(_anchor!);
    final unreadOnly = filter == 'unread';

    final notices = <Map<String, dynamic>>[
      // To see the empty state, comment out the line below.
      ..._db!.values,
    ];

    final visible = answerEmpty()
        ? const <Map<String, dynamic>>[]
        : notices
              .where((n) => !unreadOnly || n['is_read'] != true)
              .map(
                (n) => {
                  ...n,
                  'published_at': DateTime.parse(
                    n['published_at'] as String,
                  ).add(shift).toIso8601String(),
                },
              )
              .toList();

    return _json(200, {
      'server_time': now.toIso8601String(),
      'notices': visible,
    });
  }

  ResponseBody _setRead(String id, {required bool isRead}) {
    if (shouldFailSave()) return _json(500, {'error': 'save_failed'});
    final notice = _db![id];
    if (notice == null) return _json(404, {'error': 'not_found'});
    notice['is_read'] = isRead;
    return _json(200, {'id': id, 'is_read': isRead});
  }

  ResponseBody _markAllRead() {
    if (shouldFailSave()) return _json(500, {'error': 'save_failed'});
    var updated = 0;
    for (final notice in _db!.values) {
      if (notice['is_read'] != true) {
        notice['is_read'] = true;
        updated++;
      }
    }
    return _json(200, {'updated': updated});
  }

  Future<void> _ensureLoaded() async {
    if (_db != null) return;
    final raw = await _bundle.loadString(assetPath, cache: false);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _anchor = DateTime.parse(decoded['anchor_time'] as String);
    _db = {
      for (final item in decoded['notices'] as List<dynamic>)
        (item as Map<String, dynamic>)['id'] as String: Map.of(item),
    };
  }

  ResponseBody _json(int status, Object body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
