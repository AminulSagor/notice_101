import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.freezed.dart';
part 'debug_switches.g.dart';

@freezed
abstract class DebugSwitchState with _$DebugSwitchState {
  const factory DebugSwitchState({
    @Default(false) bool failNextLoad,
    @Default(false) bool failNextSave,
    @Default(false) bool emptyResponse,
  }) = _DebugSwitchState;
}

/// Small debug switches that let the mock API fail on purpose.
///
/// There are no random errors: a fail switch makes the next load or save
/// fail exactly once and then turns itself off.
@Riverpod(keepAlive: true)
class DebugSwitches extends _$DebugSwitches {
  @override
  DebugSwitchState build() => const DebugSwitchState();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setEmptyResponse(bool value) =>
      state = state.copyWith(emptyResponse: value);

  /// Returns true once if the next load should fail, then resets.
  bool consumeFailNextLoad() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  /// Returns true once if the next save should fail, then resets.
  bool consumeFailNextSave() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }
}
