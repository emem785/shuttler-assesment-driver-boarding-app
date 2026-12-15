import '../../../../core/database/app_database.dart';
import '../../domain/entities/item_outcome.dart';
import '../../domain/entities/sync_event_entity.dart';

class SettleResult {
  const SettleResult({
    this.succeeded = 0,
    this.rejected = 0,
    this.transient = 0,
    this.dead = 0,
    this.released = 0,
  });

  final int succeeded;
  final int rejected;
  final int transient;
  final int dead;
  final int released;

  int get settled {
    return succeeded + rejected + dead;
  }
}

abstract interface class SyncLocalDataSource {

  Future<void> resetStaleInFlight();

  Future<List<SyncOutboxData>> claimDueBatch({int limit = 25});

  Future<SettleResult> settle(
    List<SyncOutboxData> claimed,
    Map<String, ItemOutcome> outcomes,
  );

  Future<DateTime?> earliestRetryAt();

  Future<String> deviceId();
  Future<int> manifestVersion(String tripId);

  Stream<SyncSnapshot> watchSnapshot();

  Future<void> retryFailed(int id);

  Future<void> discardFailed(int id);
}
