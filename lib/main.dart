import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/localization/app_locales.dart';
import 'core/storage/shared_preferences_provider.dart';
import 'features/notices/data/notice_data_providers.dart';
import 'features/notices/domain/repositories/notice_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers by default. Here a failed load
      // should show the error state and wait for the student to tap Retry.
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        // The one place the data layer is wired to the domain contract.
        noticeRepositoryProvider.overrideWith(
          (ref) => ref.watch(noticeRepositoryImplProvider),
        ),
      ],
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        path: AppLocales.path,
        fallbackLocale: AppLocales.en,
        child: const NoticeApp(),
      ),
    ),
  );
}
