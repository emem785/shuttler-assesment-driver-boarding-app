import 'package:driver_boarding_app/core/network/refresh_signals.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_connectivity.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late FakeConnectivity connectivity;
  late int signals;

  Future<void> watchFrom({required bool online}) async {
    connectivity = FakeConnectivity(online: online);
    signals = 0;
    final subscription = RefreshSignals(connectivity: connectivity)
        .watch()
        .listen((_) {
          signals++;
        });
    addTearDown(() async {
      await subscription.cancel();
      await connectivity.close();
    });
    await pumpEventQueue();
  }

  Future<void> moveThrough(List<AppLifecycleState> states) async {
    states.forEach(binding.handleAppLifecycleStateChanged);
    await pumpEventQueue();
  }

  test('a network report while already online does not signal', () async {
    await watchFrom(online: true);

    connectivity.setOnline(true);
    connectivity.setOnline(true);
    await pumpEventQueue();

    expect(signals, 0);
  });

  test('signals once on reconnect, not when going offline', () async {
    await watchFrom(online: true);

    connectivity.setOnline(false);
    await pumpEventQueue();
    expect(signals, 0);

    connectivity.setOnline(true);
    connectivity.setOnline(true);
    await pumpEventQueue();
    expect(signals, 1);
  });

  test('signals on the first connection after starting offline', () async {
    await watchFrom(online: false);

    connectivity.setOnline(true);
    await pumpEventQueue();

    expect(signals, 1);
  });

  test('resuming without leaving the app does not signal', () async {
    await watchFrom(online: true);

    await moveThrough([AppLifecycleState.inactive, AppLifecycleState.resumed]);

    expect(signals, 0);
  });

  test('signals when the app returns from the background', () async {
    await watchFrom(online: true);

    await moveThrough([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);

    expect(signals, 1);
  });
}
