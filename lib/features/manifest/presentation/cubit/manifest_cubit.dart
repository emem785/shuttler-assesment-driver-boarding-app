import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/manifest_entity.dart';
import '../../domain/repositories/manifest_repository.dart';
import 'manifest_state.dart';

class ManifestCubit extends Cubit<ManifestState> {
  ManifestCubit({required this._repository})
    : super(const ManifestInitial(''));

  final ManifestRepository _repository;

  StreamSubscription<ManifestEntity>? _subscription;
  ManifestUpdateSummary _update = ManifestUpdateSummary.none;

  Future<void> start(String tripId) async {
    emit(ManifestInitial(tripId));

    final stream = _repository.watchManifest(tripId);
    await _subscription?.cancel();
    _subscription = stream.listen(_onManifest);
    await refresh();
  }

  Future<void> refresh() async {
    try {
      final summary = await _repository.refreshManifest(state.tripId);
      if (summary.hasChanges) {
        _showUpdate(summary);
      }
    } on Failure catch (failure) {
      _onRefreshFailure(failure);
    }
  }

  void dismissUpdate() {
    _showUpdate(ManifestUpdateSummary.none);
  }

  void openBoarding(String tripId) {
    final current = state;
    final manifest = current is ManifestLoaded ? current.manifest : null;
    _request(ManifestBoardingRequested(
      tripId,
      stopName: manifest?.currentStop?.name ?? '',
      boardedCount: manifest?.stopBoarded ?? 0,
      totalCount: manifest?.stopTotal ?? 0,
    ));
  }

  void openStopDeparture(String tripId) {
    _request(ManifestStopDepartureRequested(tripId));
  }

  void openSyncQueue() {
    _request(ManifestSyncQueueRequested(state.tripId));
  }

  void _request(ManifestState request) {
    final previous = state;
    emit(request);
    emit(previous);
  }

  void _onManifest(ManifestEntity manifest) {
    emit(ManifestLoaded(state.tripId ,manifest: manifest, update: _update));
  }

  void _showUpdate(ManifestUpdateSummary summary) {
    _update = summary;
    final current = state;
    if (current is ManifestLoaded) {
      emit(current.copyWith(update: summary));
    }
  }

  void _onRefreshFailure(Failure failure) {
    if (state is ManifestInitial || state is ManifestLoadFailure) {
      emit(ManifestLoadFailure(failure.message ?? 'Could not load manifest', state.tripId));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
