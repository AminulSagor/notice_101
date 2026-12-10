/// The only error type that leaves the data layer. The UI maps it to
/// friendly, translated text and never shows the raw cause.
class NoticeException implements Exception {
  const NoticeException(this.kind, [this.cause]);

  final NoticeErrorKind kind;
  final Object? cause;

  @override
  String toString() => 'NoticeException($kind)';
}

enum NoticeErrorKind { offline, server, unknown }
