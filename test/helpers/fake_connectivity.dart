import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeConnectivity implements Connectivity {
  FakeConnectivity({bool online = true}) : _results = _resultsFor(online);

  final _changes = StreamController<List<ConnectivityResult>>.broadcast();
  List<ConnectivityResult> _results;

  void setOnline(bool online, {bool notify = true}) {
    _results = _resultsFor(online);
    if (notify) _changes.add(_results);
  }

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    return _results;
  }

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged {
    return _changes.stream;
  }

  Future<void> close() {
    return _changes.close();
  }

  static List<ConnectivityResult> _resultsFor(bool online) {
    return [online ? ConnectivityResult.wifi : ConnectivityResult.none];
  }
}

void stubConnectivityPlugin() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized()
      .defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity'),
    (call) async => ['none'],
  );
  messenger.setMockStreamHandler(
    const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
    MockStreamHandler.inline(onListen: (_, _) {}),
  );
}
