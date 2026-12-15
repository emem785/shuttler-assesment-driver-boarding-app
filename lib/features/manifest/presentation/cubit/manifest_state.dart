import 'package:equatable/equatable.dart';

sealed class ManifestState extends Equatable {
  const ManifestState();

  @override
  List<Object?> get props {
    return [];
  }
}

final class ManifestInitial extends ManifestState {
  const ManifestInitial();
}

final class ManifestBoardingRequested extends ManifestState {
  const ManifestBoardingRequested(this.tripId);

  final String tripId;

  @override
  List<Object?> get props {
    return [tripId];
  }
}

final class ManifestSyncQueueRequested extends ManifestState {
  const ManifestSyncQueueRequested();
}
