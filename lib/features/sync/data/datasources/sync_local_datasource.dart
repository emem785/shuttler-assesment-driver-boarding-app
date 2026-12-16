import '../../../../core/database/app_database.dart';
import '../../domain/entities/sync_event_entity.dart';
import '../models/trip_events_models.dart';

abstract interface class SyncLocalDataSource {
  Stream<void> watchNewEvents();

  Future<List<List<SyncOutboxData>>> pendingRequests({int maxEvents = 25});

  Future<void> saveResults(
    List<SyncOutboxData> events,
    List<EventResultDto> results, {
    int? manifestVersion,
  });

  Future<String> deviceId();

  Stream<SyncSnapshot> watchSnapshot();

  Future<void> retryFailed(int id);

  Future<void> discardFailed(int id);
}
