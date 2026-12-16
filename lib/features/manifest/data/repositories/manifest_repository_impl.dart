import 'package:flowx/flowx.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/manifest_entity.dart';
import '../../domain/repositories/manifest_repository.dart';
import '../datasources/manifest_local_datasource.dart';
import '../datasources/manifest_remote_datasource.dart';

class ManifestRepositoryImpl implements ManifestRepository {
  const ManifestRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ManifestRemoteDataSource remoteDataSource;
  final ManifestLocalDataSource localDataSource;
  final DateTime Function() _clock;

  @override
  Stream<ManifestEntity> watchManifest(String tripId) {
    return localDataSource.watchChanges().asyncMap((_) {
      return _load(tripId);
    }).where((manifest) => manifest != null).cast<ManifestEntity>();
  }

  @override
  Flow<ManifestUpdateSummary> refreshManifest(String tripId) {
    return flow<ManifestUpdateSummary>((collector) async {
      final model = await remoteDataSource.fetchManifest(tripId);

      final before = await localDataSource.passengers(tripId);
      final hadManifest = before.isNotEmpty;
      final previous = {for (final p in before) p.bookingId: p.status};
      final progress = {
        for (final p in before)
          if (p.status != PassengerStatus.booked &&
              p.status != PassengerStatus.cancelled)
            p.bookingId: p.status,
      };
      final now = _clock().toUtc();

      await localDataSource.replaceManifest(
        tripId: tripId,
        version: model.manifestVersion,
        routeName: model.routeName,
        stops: [
          for (final s in model.stops)
            RouteStop(
              id: s.stopId,
              tripId: tripId,
              name: s.name,
              sequenceOrder: s.order,
            ),
        ],
        passengers: [
          for (final b in model.bookings)
            Passenger(
              bookingId: b.bookingId,
              tripId: tripId,
              pickupStopId: b.pickupStopId,
              fullName: b.riderFirstName,
              seat: b.seat,
              boardingCode: b.boardingCode,
              status: b.isCancelled
                  ? PassengerStatus.cancelled
                  : progress[b.bookingId] ?? PassengerStatus.booked,
              updatedAt: now,
            ),
        ],
      );

      if (!hadManifest) {
        collector.emit(ManifestUpdateSummary.none);
        return;
      }

      final after = await localDataSource.passengers(tripId);
      collector.emit(ManifestUpdateSummary(
        addedBookingIds: {
          for (final p in after)
            if (!previous.containsKey(p.bookingId)) p.bookingId,
        },
        cancelledCount: after
            .where(
              (p) =>
                  p.status == PassengerStatus.cancelled &&
                  previous.containsKey(p.bookingId) &&
                  previous[p.bookingId] != PassengerStatus.cancelled,
            )
            .length,
      ));
    });
  }

  Future<ManifestEntity?> _load(String tripId) async {
    final meta = await localDataSource.tripMeta(tripId);
    final stops = await localDataSource.stops(tripId);
    if (meta == null || stops.isEmpty) {
      return null;
    }
    final passengers = await localDataSource.passengers(tripId);
    final storedStopId = await localDataSource.currentStopId(tripId);
    final pendingEvents = await localDataSource.openEventCount(tripId);
    final cancelledAlerts = await localDataSource.cancelledAlertCount(tripId);
    final serverVersion = await localDataSource.serverVersion(tripId);

    final foundIndex = stops.indexWhere((s) => s.id == storedStopId);
    final currentIndex = foundIndex < 0 ? 0 : foundIndex;
    final currentStop = stops[currentIndex];

    final active = passengers.where(
      (p) => p.status != PassengerStatus.cancelled,
    );

    return ManifestEntity(
      tripId: tripId,
      routeName: meta.routeName,
      version: meta.manifestVersion,
      stops: [
        for (var i = 0; i < stops.length; i++)
          _stopEntity(stops[i], i, currentIndex, stops.length, active),
      ],
      riders: [
        for (final p in passengers)
          if (p.pickupStopId == currentStop.id)
            ManifestRiderEntity(
              bookingId: p.bookingId,
              firstName: p.fullName,
              seat: p.seat,
              status: p.status,
            ),
      ],
      tripBoarded: active.where((p) => p.status == PassengerStatus.boarded).length,
      tripTotal: active.length,
      pendingEvents: pendingEvents,
      cancelledAlertCount: cancelledAlerts,
      serverVersion: serverVersion,
    );
  }

  ManifestStopEntity _stopEntity(
    RouteStop stop,
    int index,
    int currentIndex,
    int stopCount,
    Iterable<Passenger> active,
  ) {
    final here = active.where((p) => p.pickupStopId == stop.id);
    return ManifestStopEntity(
      id: stop.id,
      name: stop.name,
      number: index + 1,
      state: index < currentIndex
          ? ManifestStopState.done
          : index == currentIndex
          ? ManifestStopState.current
          : ManifestStopState.upcoming,
      isLast: index == stopCount - 1,
      boardedCount: here.where((p) => p.status == PassengerStatus.boarded).length,
      riderCount: here.length,
    );
  }
}
