import 'package:driver_boarding_app/core/di/dependency_registry.dart';
import 'package:driver_boarding_app/core/di/locator.dart';
import 'package:driver_boarding_app/features/debug/domain/repositories/debug_repository.dart';
import 'package:driver_boarding_app/features/debug/presentation/pages/debug_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/test_db.dart';

void main() {
  setUp(() {
    stubConnectivityPlugin();
    configureDependencies(openDatabase: openTestDb);
  });

  tearDown(() async {
    await resetDependencies();
  });

  testWidgets('the switch turns the connection off and on', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DebugPage()));
    final repository = Locator.get<DebugRepository>();

    expect(find.text('Online'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    expect(repository.isOnline, isFalse);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Online'), findsOneWidget);
    expect(repository.isOnline, isTrue);
  });
}
