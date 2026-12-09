import 'package:connectivity_plus/connectivity_plus.dart';

/// Повідомляє, коли мережа з'явилася, — тоді відправляється черга.
class ConnectivityService {
  Stream<void> get restored => Connectivity().onConnectivityChanged
      .where((results) => !results.contains(ConnectivityResult.none))
      .map((_) {});
}
