import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;

class RefreshSignals {
  RefreshSignals({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Stream<void> watch() {
    late final StreamController<void> controller;
    StreamSubscription<List<ConnectivityResult>>? network;
    AppLifecycleListener? lifecycle;
    bool? wasOnline;
    var wasHidden = false;

    controller = StreamController<void>(
      onListen: () async {
        lifecycle = AppLifecycleListener(
          onHide: () {
            wasHidden = true;
          },
          onResume: () {
            if (wasHidden) controller.add(null);
            wasHidden = false;
          },
        );
        network = _connectivity.onConnectivityChanged.listen((results) {
          final isOnline = _hasNetwork(results);
          if (isOnline && wasOnline == false) controller.add(null);
          wasOnline = isOnline;
        });
        final initial = await _connectivity.checkConnectivity();
        wasOnline ??= _hasNetwork(initial);
      },
      onCancel: () async {
        lifecycle?.dispose();
        await network?.cancel();
      },
    );
    return controller.stream;
  }

  bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
