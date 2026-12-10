import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_provider.g.dart';

/// Used by the mock API so that turning off Wi-Fi and mobile data
/// shows the real error state, even though no request leaves the device.
@Riverpod(keepAlive: true)
Connectivity connectivity(Ref ref) => Connectivity();
