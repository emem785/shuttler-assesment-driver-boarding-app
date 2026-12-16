import 'package:equatable/equatable.dart';

import '../../domain/entities/manifest_entity.dart';

sealed class ManifestState extends Equatable {
  const ManifestState(this.tripId);

  final String tripId;

  @override
  List<Object?> get props {
    return [];
  }
}

final class ManifestInitial extends ManifestState {
  const ManifestInitial(
    super.tripId, {
    this.update = ManifestUpdateSummary.none,
  });

  final ManifestUpdateSummary update;

  @override
  List<Object?> get props {
    return [update];
  }
}

final class ManifestLoaded extends ManifestState {
  const ManifestLoaded(super.tripId, {
    required this.manifest,
    this.update = ManifestUpdateSummary.none
  });

  final ManifestEntity manifest;
  final ManifestUpdateSummary update;

  ManifestLoaded copyWith({
    ManifestEntity? manifest,
    ManifestUpdateSummary? update,
    String? tripId,
  }) {
    return ManifestLoaded(
      tripId ?? super.tripId,
      manifest: manifest ?? this.manifest,
      update: update ?? this.update,
    );
  }

  @override
  List<Object?> get props {
    return [manifest, update];
  }
}

final class ManifestLoadFailure extends ManifestState {
  const ManifestLoadFailure(this.message, super.tripId);

  final String message;

  @override
  List<Object?> get props {
    return [message];
  }
}

sealed class ManifestNavigationRequested extends ManifestState {
  const ManifestNavigationRequested(super.tripId, {required this.previous});

  final ManifestState previous;

  @override
  List<Object?> get props {
    return [tripId, previous];
  }
}

final class ManifestBoardingRequested extends ManifestNavigationRequested {
  const ManifestBoardingRequested(
    super.tripId, {
    required super.previous,
    this.stopName = '',
    this.boardedCount = 0,
    this.totalCount = 0,
  });

  final String stopName;
  final int boardedCount;
  final int totalCount;

  @override
  List<Object?> get props {
    return [...super.props, stopName, boardedCount, totalCount];
  }
}

final class ManifestStopDepartureRequested extends ManifestNavigationRequested {
  const ManifestStopDepartureRequested(
    super.tripId, {
    required super.previous,
  });
}

final class ManifestSyncQueueRequested extends ManifestNavigationRequested {
  const ManifestSyncQueueRequested(super.tripId, {required super.previous});
}

final class ManifestDebugRequested extends ManifestNavigationRequested {
  const ManifestDebugRequested(super.tripId, {required super.previous});
}
