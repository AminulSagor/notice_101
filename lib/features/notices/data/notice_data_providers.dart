import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_switches.dart';
import '../../../core/network/connectivity_provider.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import 'datasources/notice_local_data_source.dart';
import 'datasources/notice_remote_data_source.dart';
import 'mock/mock_notice_api_adapter.dart';
import 'repositories/notice_repository_impl.dart';

part 'notice_data_providers.g.dart';

@Riverpod(keepAlive: true)
MockNoticeApiAdapter mockNoticeApiAdapter(Ref ref) {
  final connectivity = ref.watch(connectivityProvider);
  return MockNoticeApiAdapter(
    isOnline: () async {
      try {
        final results = await connectivity.checkConnectivity();
        return results.isNotEmpty && !results.contains(ConnectivityResult.none);
      } on Exception {
        // If the platform cannot tell, assume online rather than block.
        return true;
      }
    },
    shouldFailLoad: () =>
        ref.read(debugSwitchesProvider.notifier).consumeFailNextLoad(),
    shouldFailSave: () =>
        ref.read(debugSwitchesProvider.notifier).consumeFailNextSave(),
    answerEmpty: () => ref.read(debugSwitchesProvider).emptyResponse,
  );
}

@Riverpod(keepAlive: true)
Dio noticeDio(Ref ref) {
  // No real host and no API keys: every request is answered by the adapter.
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'));
  dio.httpClientAdapter = ref.watch(mockNoticeApiAdapterProvider);
  return dio;
}

@Riverpod(keepAlive: true)
NoticeRemoteDataSource noticeRemoteDataSource(Ref ref) =>
    NoticeRemoteDataSource(ref.watch(noticeDioProvider));

@Riverpod(keepAlive: true)
NoticeLocalDataSource noticeLocalDataSource(Ref ref) =>
    NoticeLocalDataSource(ref.watch(sharedPreferencesProvider));

@Riverpod(keepAlive: true)
NoticeRepositoryImpl noticeRepositoryImpl(Ref ref) => NoticeRepositoryImpl(
  remote: ref.watch(noticeRemoteDataSourceProvider),
  local: ref.watch(noticeLocalDataSourceProvider),
);
