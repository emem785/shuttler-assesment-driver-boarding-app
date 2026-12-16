import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:driver_boarding_app/core/network/refresh_signals.dart';
import 'package:driver_boarding_app/core/network/simulated_connectivity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_connectivity.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeConnectivity device;
  late SimulatedConnectivity connectivity;

  setUp(() {
    device = FakeConnectivity();
    connectivity = SimulatedConnectivity(delegate: device);
  });

  tearDown(() async {
    await connectivity.dispose();
    await device.close();
  });

  test('follows the device while switched on', () async {
    expect(connectivity.isOnline, isTrue);
    expect(await connectivity.checkConnectivity(), [ConnectivityResult.wifi]);

    device.setOnline(false, notify: false);
    expect(await connectivity.checkConnectivity(), [ConnectivityResult.none]);
  });

  test('reports no network while switched off', () async {
    await connectivity.setOnline(false);

    expect(connectivity.isOnline, isFalse);
    expect(await connectivity.checkConnectivity(), [ConnectivityResult.none]);
  });

  test('tells every listener about each switch', () async {
    final first = <List<ConnectivityResult>>[];
    final second = <List<ConnectivityResult>>[];
    final subscriptions = [
      connectivity.onConnectivityChanged.listen(first.add),
      connectivity.onConnectivityChanged.listen(second.add),
    ];

    await connectivity.setOnline(false);
    await connectivity.setOnline(true);
    await pumpEventQueue();

    const expected = [
      [ConnectivityResult.none],
      [ConnectivityResult.wifi],
    ];
    expect(first, expected);
    expect(second, expected);

    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
  });

  test('ignores device changes while switched off', () async {
    final results = <List<ConnectivityResult>>[];
    final subscription = connectivity.onConnectivityChanged.listen(results.add);
    await connectivity.setOnline(false);

    device.setOnline(true);
    await pumpEventQueue();

    expect(results, [
      [ConnectivityResult.none],
    ]);
    await subscription.cancel();
  });

  test('switching back on signals a refresh', () async {
    var signals = 0;
    final subscription = RefreshSignals(connectivity: connectivity)
        .watch()
        .listen((_) {
          signals++;
        });

    await connectivity.setOnline(false);
    await pumpEventQueue();
    expect(signals, 0);

    await connectivity.setOnline(true);
    await pumpEventQueue();
    expect(signals, 1);

    await subscription.cancel();
  });
}
