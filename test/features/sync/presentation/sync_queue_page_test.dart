import 'package:driver_boarding_app/core/database/enums.dart';
import 'package:driver_boarding_app/features/sync/domain/entities/sync_event_entity.dart';
import 'package:driver_boarding_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:driver_boarding_app/features/sync/presentation/pages/sync_queue_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_sync_repository.dart';

SyncEventEntity _event(int id, OutboxStatus status, {String? error}) {
  return SyncEventEntity(
    id: id,
    eventId: 'evt_$id',
    tripId: 'trp_1',
    bookingId: 'bk_$id',
    type: TripEventType.boarded,
    status: status,
    occurredAt: DateTime(2026, 12, 8, 7, 44),
    passengerName: 'Tunde',
    seat: '4B',
    lastError: error,
  );
}

void main() {
  late FakeSyncRepository repository;

  setUp(() {
    repository = FakeSyncRepository();
    GetIt.instance.registerSingleton<SyncRepository>(repository);
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  Future<void> open(
    WidgetTester tester, {
    required SyncSnapshot snapshot,
    bool online = true,
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: SyncQueuePage()));
    await tester.pump();
    repository.snapshots.add(snapshot);
    repository.online.add(online);
    await tester.pumpAndSettle();
  }

  testWidgets('shows counts, retrying pill and rejection card', (tester) async {
    await open(
      tester,
      online: false,
      snapshot: SyncSnapshot(
        queue: [_event(1, OutboxStatus.pending)],
        failed: [_event(2, OutboxStatus.rejected, error: 'Booking cancelled')],
        acceptedCount: 9,
        lastSyncAt: DateTime(2026, 12, 8, 7, 52),
      ),
    );

    expect(find.text('1 event'), findsOneWidget);
    expect(find.text('Offline · retrying'), findsOneWidget);
    expect(find.text('Last sync 07:52'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Tunde · 4B'), findsOneWidget);
    expect(find.textContaining('Booking cancelled', findRichText: true), findsOneWidget);
  });

  testWidgets('Try now, Retry and Discard reach the repository', (tester) async {
    await open(
      tester,
      snapshot: SyncSnapshot(
        queue: const [],
        failed: [_event(2, OutboxStatus.rejected, error: 'Wrong trip')],
      ),
    );

    await tester.tap(find.text('Try now'));
    await tester.tap(find.text('Retry'));
    await tester.tap(find.text('Discard'));

    expect(repository.syncNowCalls, 1);
    expect(repository.retried, [2]);
    expect(repository.discarded, [2]);
  });

  testWidgets('hides the retrying pill when online', (tester) async {
    await open(
      tester,
      snapshot: SyncSnapshot(
        queue: [_event(1, OutboxStatus.pending)],
        failed: const [],
      ),
    );

    expect(find.text('Offline · retrying'), findsNothing);
    expect(find.text('Last sync never'), findsOneWidget);
    expect(find.text('Nothing needs your attention'), findsOneWidget);
  });

  testWidgets('a cancellation is acknowledged, not retried', (tester) async {
    await open(
      tester,
      snapshot: SyncSnapshot(
        queue: const [],
        failed: [
          _event(2, OutboxStatus.rejected, error: bookingCancelledReason),
        ],
      ),
    );

    expect(
      find.textContaining('Check with the rider.', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsNothing);
    await tester.tap(find.text('Acknowledge'));

    expect(repository.discarded, [2]);
  });
}
