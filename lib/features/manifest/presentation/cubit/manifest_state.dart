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
  const ManifestInitial(super.tripId);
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

final class ManifestBoardingRequested extends ManifestState {
  const ManifestBoardingRequested(
    super.tripId, {
    this.stopName = '',
    this.boardedCount = 0,
    this.totalCount = 0,
  });

  final String stopName;
  final int boardedCount;
  final int totalCount;

  @override
  List<Object?> get props {
    return [tripId, stopName, boardedCount, totalCount];
  }
}

final class ManifestStopDepartureRequested extends ManifestState {
  const ManifestStopDepartureRequested(super.tripId);

  @override
  List<Object?> get props {
    return [tripId];
  }
}

final class ManifestSyncQueueRequested extends ManifestState {
  const ManifestSyncQueueRequested(super.tripId);
}
