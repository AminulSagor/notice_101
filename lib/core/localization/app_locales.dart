import 'package:flutter/widgets.dart';

abstract final class AppLocales {
  static const Locale en = Locale('en');
  static const Locale bn = Locale('bn');
  static const List<Locale> supported = [en, bn];
  static const String path = 'assets/translations';

  static bool isBangla(Locale locale) => locale.languageCode == bn.languageCode;
}
