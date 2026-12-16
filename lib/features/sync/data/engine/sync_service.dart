import 'dart:async';
import 'dart:convert';
import 'dart:developer' show log;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flowx/flowx.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;

import '../../../../core/database/app_database.dart';
import '../../../../core/error/failures.dart';
import '../datasources/sync_local_datasource.dart';
import '../datasources/sync_remote_datasource.dart';
import '../models/trip_events_models.dart';

class SyncService {
  SyncService({
    required this._local,
    required this._remote,
    Connectivity? connectivity,
    this._retryPolicy = _defaultRetryPolicy,
    this.debounce = const Duration(milliseconds: 300),
    this.requestTimeout = const Duration(seconds: 30),
  }) : _connectivity = connectivity ?? Connectivity();

  static const _deviceId = 'dev_7f3b2c1e-9a4d-4e8b-b6f2-1c5d8a0e3b47';

  final SyncLocalDataSource _local;
  final SyncRemoteDataSource _remote;
  final Connectivity _connectivity;
  final RetryPolicy Function() _retryPolicy;
  final Duration debounce;
  final Duration requestTimeout;

  final _triggers = StreamController<void>();
  final _cancellation = CancellationSignal();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<void>? _newEventsSubscription;
  AppLifecycleListener? _lifecycle;
  Timer? _debounceTimer;
  bool _started = false;

  static RetryPolicy _defaultRetryPolicy() {
    return RetryPolicy.linearBackoff(
      baseDelay: const Duration(seconds: 2),
      maxDelay: const Duration(seconds: 15),
      maxAttempts: 10,
    );
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;

    runWithCancellationSignal(_cancellation, () {
      _triggers.stream
          .asFlow()
          .conflateMap((_) => _runRound())
          .asStream()
          .listen((_) {});
    });

    _lifecycle = AppLifecycleListener(onResume: requestSync);
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      if (_hasNetwork(results)) requestSync();
    });
    _newEventsSubscription = _local.watchNewEvents().listen((_) {
      requestSync();
    });

    requestSync();
  }

  Stream<bool> watchOnline() async* {
    yield _hasNetwork(await _connectivity.checkConnectivity());
    yield* _connectivity.onConnectivityChanged.map(_hasNetwork);
  }

  void requestSync() {
    if (_triggers.isClosed) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => _triggers.add(null));
  }

  Future<void> dispose() async {
    _lifecycle?.dispose();
    _lifecycle = null;
    _cancellation.cancel();
    await _newEventsSubscription?.cancel();
    await _connectivitySubscription?.cancel();
    _debounceTimer?.cancel();
    unawaited(_triggers.close());
  }

  Future<void> _runRound() async {
    try {
      await _syncPending();
    } on CancellationException {
      return;
    } catch (error, stackTrace) {
      log('Sync round stopped', error: error, stackTrace: stackTrace);
    }
  }

  Future<void> _syncPending() async {
    if (!_hasNetwork(await _connectivity.checkConnectivity())) return;

    for (final events in await _local.pendingRequests()) {
      try {
        await _send(events);
      } catch (error) {
        if (!_isRefused(error)) rethrow;
        await _local.saveResults(events, _refusedResults(events, error));
      }
    }
  }

  Future<void> _send(List<SyncOutboxData> events) async {
    await flow<TripEventsResponse>((collector) async {
          collector.emit(
            await _remote.postTripEvents(
              events.first.tripId,
              await _requestFor(events),
            ),
          );
        })
        .timeout(requestTimeout)
        .retryWith((cause) {
          return _isRetryable(cause) ? _retryPolicy() : RetryPolicy.noRetry();
        })
        .collect((response) {
          return _local.saveResults(
            events,
            response.results,
            manifestVersion: response.manifestVersion,
          );
        });
  }

  Future<TripEventsRequest> _requestFor(List<SyncOutboxData> events) async {
    return TripEventsRequest(
      deviceId: _deviceId,
      events: events.map((e) {
        return TripEventDto.fromJson(
          jsonDecode(e.payloadJson) as Map<String, dynamic>,
        );
      }).toList(),
    );
  }

  List<EventResultDto> _refusedResults(
    List<SyncOutboxData> events,
    Object error,
  ) {
    final statusCode = switch (Failure.from(error)) {
      ServerFailure(:final statusCode) => statusCode,
      _ => null,
    };
    return [
      for (final event in events)
        EventResultDto(
          eventId: event.eventId,
          outcome: EventOutcomeDto.rejected,
          reason: 'Request refused ($statusCode)',
        ),
    ];
  }

  bool _isRetryable(Object error) {
    if (error is TimeoutCancellationException) return true;
    return switch (Failure.from(error)) {
      NetworkFailure() || TimeoutFailure() => true,
      ServerFailure() => !_isRefused(error),
      UnauthorizedFailure() || UnknownFailure() => false,
    };
  }

  bool _isRefused(Object error) {
    return switch (Failure.from(error)) {
      ServerFailure(statusCode: 408 || 429) => false,
      ServerFailure(statusCode: final int code) => code >= 400 && code < 500,
      _ => false,
    };
  }

  bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
