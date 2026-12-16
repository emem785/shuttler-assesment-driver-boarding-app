import 'package:drift_flutter/drift_flutter.dart';
import 'package:driver_boarding_app/app/app.dart';
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/design_system/design_system.dart';
import 'package:driver_boarding_app/core/di/dependency_registry.dart';
import 'package:driver_boarding_app/core/di/locator.dart';
import 'package:driver_boarding_app/core/network/dio_client.dart';
import 'package:driver_boarding_app/core/network/events_mock_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/asset_response_interceptor.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('driver boards a rider, leaves the stop and syncs', (
    tester,
  ) async {
    final databaseName = 'it_${DateTime.now().microsecondsSinceEpoch}';
    configureDependencies(
      openDatabase: () {
        return AppDatabase(driftDatabase(name: databaseName));
      },
    );
    Locator.get<DioClient>().dio.interceptors.insert(
      0,
      EventsMockInterceptor(AssetResponseInterceptor()),
    );
    addTearDown(resetDependencies);

    await tester.pumpWidget(App());

    await tester.tapWhenFound(find.text('Scan to board'));
    await tester.waitFor(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'K7M2QP');
    await tester.waitFor(find.text('Boarded'));
    await tester.waitFor(find.text('Boarded'), gone: true);
    await tester.tapWhenFound(find.byIcon(Icons.close));
    await tester.waitFor(find.text('Board riders'), gone: true);

    await tester.tapWhenFound(find.text('Leave stop'));
    await tester.tapWhenFound(find.text('Mark 4 no-shows and leave'));
    await tester.waitFor(find.text('Not leaving yet'), gone: true);

    await tester.tapWhenFound(
      find.byWidgetPredicate((widget) => widget is ConnectionPill),
    );
    await tester.waitFor(find.text('0 events'));
  });
}

extension on WidgetTester {
  Future<void> waitFor(Finder finder, {bool gone = false}) async {
    for (var attempt = 0; attempt < 300; attempt++) {
      await pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isEmpty == gone) {
        return;
      }
    }
    fail('Timed out waiting for $finder');
  }

  Future<void> tapWhenFound(Finder finder) async {
    await waitFor(finder);
    await pump(const Duration(milliseconds: 500));
    await tap(finder);
  }
}
