import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/item_outcome.dart';
import '../datasources/sync_local_datasource.dart';
import '../datasources/sync_remote_datasource.dart';
import '../models/trip_events_models.dart';

class BatchSyncResult {
  const BatchSyncResult({
    this.tripId,
    this.claimedCount = 0,
    this.settle = const SettleResult(),
    this.serverManifestVersion,
    this.manifestStale = false,
    this.authRequired = false,
  });

  static const empty = BatchSyncResult();

  final String? tripId;
  final int claimedCount;
  final SettleResult settle;
  final int? serverManifestVersion;

  final bool manifestStale;

  final bool authRequired;

  bool get madeProgress {
    return settle.settled > 0;
  }
}

class SyncEngine {
  SyncEngine({
    required this._local,
    required this._remote,
    this.batchSize = 25,
  });

  final SyncLocalDataSource _local;
  final SyncRemoteDataSource _remote;
  final int batchSize;

  Future<BatchSyncResult>? _activeDrain;
  bool _authBlocked = false;

  bool get isAuthBlocked {
    return _authBlocked;
  }

  void resume() {
    _authBlocked = false;
  }

  Future<void> recoverStaleInFlight() {
    return _local.resetStaleInFlight();
  }

  Future<BatchSyncResult> drainOnce() {
    final existing = _activeDrain;
    if (existing != null) return existing;
    if (_authBlocked) {
      return Future.value(const BatchSyncResult(authRequired: true));
    }

    final future = _runDrain().whenComplete(() => _activeDrain = null);
    _activeDrain = future;
    return future;
  }

  Future<BatchSyncResult> _runDrain() async {
    final claimed = await _local.claimDueBatch(limit: batchSize);
    if (claimed.isEmpty) return BatchSyncResult.empty;
    final tripId = claimed.first.tripId;

    Map<String, ItemOutcome> outcomes;
    int? serverVersion;
    try {
      final response = await _remote.postTripEvents(
        tripId,
        TripEventsRequest(
          deviceId: await _local.deviceId(),
          events: [
            for (final row in claimed)
              TripEventDto.fromJson(
                jsonDecode(row.payloadJson) as Map<String, dynamic>,
              ),
          ],
        ),
      );
      serverVersion = response.manifestVersion;
      outcomes = _mapResults(response.results);
    } on DioException catch (e) {
      final failure = e.error;
      if (failure is UnauthorizedFailure ||
          const {401, 403}.contains(e.response?.statusCode)) {
        _authBlocked = true;
        outcomes = _all(claimed, const ItemReleased());
      } else {
        outcomes = _all(
          claimed,
          ItemTransientFailure(
            _describe(e),
            retryAfter: _retryAfter(e.response?.headers),
          ),
        );
      }
    } catch (e) {
      outcomes = _all(claimed, ItemTransientFailure(e.toString()));
    }

    final settle = await _local.settle(claimed, outcomes);
    final stale =
        serverVersion != null &&
        serverVersion > await _local.manifestVersion(tripId);

    return BatchSyncResult(
      tripId: tripId,
      claimedCount: claimed.length,
      settle: settle,
      serverManifestVersion: serverVersion,
      manifestStale: stale,
      authRequired: _authBlocked,
    );
  }

  Map<String, ItemOutcome> _mapResults(List<EventResultDto> results) {
    return {
      for (final r in results)
        r.eventId: switch (r.outcome) {
          EventOutcomeDto.accepted ||
          EventOutcomeDto.duplicate => const ItemSucceeded(),
          EventOutcomeDto.rejected => ItemRejected(r.reason ?? 'rejected'),
          EventOutcomeDto.unknown => const ItemTransientFailure(
            'Unknown outcome from server',
          ),
        },
    };
  }

  Map<String, ItemOutcome> _all(
    List<SyncOutboxData> rows,
    ItemOutcome outcome,
  ) {
    return {for (final r in rows) r.eventId: outcome};
  }

  String _describe(DioException e) {
    final failure = e.error;
    final status = e.response?.statusCode;
    final kind = switch (failure) {
      NetworkFailure() => 'Network error',
      TimeoutFailure() => 'Timed out',
      ServerFailure() => 'Server error',
      _ => 'Request failed',
    };
    return status == null ? kind : '$kind ($status)';
  }

  Duration? _retryAfter(Headers? headers) {
    final value = headers?.value('retry-after');
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    if (seconds != null) return Duration(seconds: seconds);
    try {
      final at = HttpDateParser.parse(value);
      final wait = at.difference(DateTime.now().toUtc());
      return wait.isNegative ? null : wait;
    } on FormatException {
      return null;
    }
  }
}

abstract final class HttpDateParser {
  static const _months = {
    'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
    'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12,
  };

  static DateTime parse(String value) {
    final parts = value.trim().split(RegExp(r'[\s,:]+'));
    if (parts.length < 8) throw FormatException('Bad HTTP date', value);
    final month = _months[parts[2]];
    if (month == null) throw FormatException('Bad HTTP date', value);
    return DateTime.utc(
      int.parse(parts[3]),
      month,
      int.parse(parts[1]),
      int.parse(parts[4]),
      int.parse(parts[5]),
      int.parse(parts[6]),
    );
  }
}
