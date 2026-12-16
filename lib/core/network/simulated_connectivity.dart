import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class SimulatedConnectivity implements Connectivity {
  SimulatedConnectivity({Connectivity? delegate})
    : _delegate = delegate ?? Connectivity();

  static const _offline = [ConnectivityResult.none];

  final Connectivity _delegate;
  final _switches = StreamController<List<ConnectivityResult>>.broadcast();
  bool _isOnline = true;

  bool get isOnline {
    return _isOnline;
  }

  Future<void> setOnline(bool online) async {
    if (online == _isOnline) return;
    _isOnline = online;
    final results = await checkConnectivity();
    if (online != _isOnline || _switches.isClosed) return;
    _switches.add(results);
  }

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    if (!_isOnline) return _offline;
    return _delegate.checkConnectivity();
  }

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged {
    return Stream.multi((controller) {
      final device = _delegate.onConnectivityChanged.listen((results) {
        if (_isOnline) controller.add(results);
      }, onError: controller.addError);
      final switches = _switches.stream.listen(controller.add);
      controller.onCancel = () async {
        await device.cancel();
        await switches.cancel();
      };
    }, isBroadcast: true);
  }

  Future<void> dispose() {
    return _switches.close();
  }
}
