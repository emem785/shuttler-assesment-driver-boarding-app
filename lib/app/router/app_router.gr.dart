// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [BoardingPage]
class BoardingRoute extends PageRouteInfo<BoardingRouteArgs> {
  BoardingRoute({
    required String tripId,
    required String stopName,
    required int boardedCount,
    required int totalCount,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         BoardingRoute.name,
         args: BoardingRouteArgs(
           tripId: tripId,
           stopName: stopName,
           boardedCount: boardedCount,
           totalCount: totalCount,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'BoardingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<BoardingRouteArgs>();
      return BoardingPage(
        tripId: args.tripId,
        stopName: args.stopName,
        boardedCount: args.boardedCount,
        totalCount: args.totalCount,
        key: args.key,
      );
    },
  );
}

class BoardingRouteArgs {
  const BoardingRouteArgs({
    required this.tripId,
    required this.stopName,
    required this.boardedCount,
    required this.totalCount,
    this.key,
  });

  final String tripId;

  final String stopName;

  final int boardedCount;

  final int totalCount;

  final Key? key;

  @override
  String toString() {
    return 'BoardingRouteArgs{tripId: $tripId, stopName: $stopName, boardedCount: $boardedCount, totalCount: $totalCount, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BoardingRouteArgs) return false;
    return tripId == other.tripId &&
        stopName == other.stopName &&
        boardedCount == other.boardedCount &&
        totalCount == other.totalCount &&
        key == other.key;
  }

  @override
  int get hashCode =>
      tripId.hashCode ^
      stopName.hashCode ^
      boardedCount.hashCode ^
      totalCount.hashCode ^
      key.hashCode;
}

/// generated route for
/// [DebugPage]
class DebugRoute extends PageRouteInfo<void> {
  const DebugRoute({List<PageRouteInfo>? children})
    : super(DebugRoute.name, initialChildren: children);

  static const String name = 'DebugRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DebugPage();
    },
  );
}

/// generated route for
/// [ManifestPage]
class ManifestRoute extends PageRouteInfo<void> {
  const ManifestRoute({List<PageRouteInfo>? children})
    : super(ManifestRoute.name, initialChildren: children);

  static const String name = 'ManifestRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ManifestPage();
    },
  );
}

/// generated route for
/// [RejectedEventsPage]
class RejectedEventsRoute extends PageRouteInfo<void> {
  const RejectedEventsRoute({List<PageRouteInfo>? children})
    : super(RejectedEventsRoute.name, initialChildren: children);

  static const String name = 'RejectedEventsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RejectedEventsPage();
    },
  );
}

/// generated route for
/// [StopDeparturePage]
class StopDepartureRoute extends PageRouteInfo<void> {
  const StopDepartureRoute({List<PageRouteInfo>? children})
    : super(StopDepartureRoute.name, initialChildren: children);

  static const String name = 'StopDepartureRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StopDeparturePage();
    },
  );
}

/// generated route for
/// [SyncQueuePage]
class SyncQueueRoute extends PageRouteInfo<void> {
  const SyncQueueRoute({List<PageRouteInfo>? children})
    : super(SyncQueueRoute.name, initialChildren: children);

  static const String name = 'SyncQueueRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SyncQueuePage();
    },
  );
}
