import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';

enum SyncTrigger {
  appStarted,
  mutation,
  connectivityRestored,
  appResumed,
  retryDue,
  manual,
}

class SyncTriggers {
  SyncTriggers({
    this._connectivityChanges,
    this._checkConnectivity,
    this.mutationDebounce = const Duration(milliseconds: 300),
    this.listenToLifecycle = true,
  });

  final Stream<List<ConnectivityResult>>? _connectivityChanges;
  final Future<List<ConnectivityResult>> Function()? _checkConnectivity;
  final Duration mutationDebounce;
  final bool listenToLifecycle;

  final _controller = StreamController<SyncTrigger>();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  AppLifecycleListener? _lifecycle;
  Timer? _debounce;

  bool _online = true;
  bool _foreground = true;
  bool _started = false;

  Stream<SyncTrigger> get stream {
    return _controller.stream;
  }

  bool get canSyncNow {
    return _online && _foreground;
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;

    final connectivity = (_connectivityChanges == null ||
            _checkConnectivity == null)
        ? Connectivity()
        : null;
    final check = _checkConnectivity ?? connectivity!.checkConnectivity;
    final changes =
        _connectivityChanges ?? connectivity!.onConnectivityChanged;

    _online = _isOnline(await check());
    _connectivitySub = changes.listen((results) {
      final wasOnline = _online;
      _online = _isOnline(results);
      if (_online && !wasOnline) fire(SyncTrigger.connectivityRestored);
    });

    if (listenToLifecycle) {
      _lifecycle = AppLifecycleListener(onStateChange: onLifecycleChanged);
    }
    fire(SyncTrigger.appStarted);
  }

  @visibleForTesting
  void onLifecycleChanged(AppLifecycleState state) {
    final wasForeground = _foreground;
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground && !wasForeground) fire(SyncTrigger.appResumed);
  }

  void notifyMutation() {
    _debounce?.cancel();
    _debounce = Timer(mutationDebounce, () => fire(SyncTrigger.mutation));
  }

  void fire(SyncTrigger trigger) {
    if (!_controller.isClosed) _controller.add(trigger);
  }

  Future<void> dispose() async {
    _debounce?.cancel();
    _lifecycle?.dispose();
    _lifecycle = null;
    await _connectivitySub?.cancel();
    _connectivitySub = null;

    if (!_controller.isClosed) unawaited(_controller.close());
  }

  static bool _isOnline(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }
}
