import 'package:driver_boarding_app/app/app.dart';
import 'package:driver_boarding_app/app/router/app_router.dart';
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/di/dependency_registry.dart';
import 'package:driver_boarding_app/core/di/locator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/fixture_http_adapter.dart';
import '../../../helpers/test_db.dart';

Future<void> _openLeaveStop(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(App(appRouter: AppRouter()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Leave stop'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    stubConnectivityPlugin();
    configureDependencies(openDatabase: openTestDb);
    stubApiWithMockResponses();
  });

  tearDown(() async {
    await resetDependencies();
  });

  testWidgets('lists unboarded riders, all ticked', (tester) async {
    await _openLeaveStop(tester);

    expect(find.text('5 riders haven’t boarded'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(5));
    expect(
      tester.widgetList<Checkbox>(find.byType(Checkbox)).every((c) => c.value!),
      isTrue,
    );
    expect(find.text('Mark 5 no-shows and leave'), findsOneWidget);
  });

  testWidgets('unticking a rider updates the button', (tester) async {
    await _openLeaveStop(tester);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('Mark 4 no-shows and leave'), findsOneWidget);
  });

  testWidgets('unticking everyone offers to leave without no-shows', (
    tester,
  ) async {
    await _openLeaveStop(tester);

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(Checkbox).at(i));
      await tester.pumpAndSettle();
    }

    expect(find.text('Leave without marking no-shows'), findsOneWidget);
  });

  testWidgets('Not leaving yet returns to the manifest without changes', (
    tester,
  ) async {
    await _openLeaveStop(tester);

    await tester.tap(find.text('Not leaving yet'));
    await tester.pumpAndSettle();

    expect(find.text('Scan to board'), findsOneWidget);
    final db = Locator.get<AppDatabase>();
    expect(await outboxRows(db), isEmpty);
  });

  testWidgets('leaving marks no-shows, pops to the manifest and advances it', (
    tester,
  ) async {
    await _openLeaveStop(tester);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark 4 no-shows and leave'));
    await tester.pumpAndSettle();

    expect(find.text('Scan to board'), findsOneWidget);
    expect(find.textContaining('Maryland Mall'), findsWidgets);
    final db = Locator.get<AppDatabase>();
    final rows = await outboxRows(db);
    expect(rows, hasLength(4));
    expect(rows.every((r) => r.type == TripEventType.noShow), isTrue);
  });
}
