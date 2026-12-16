import 'dart:async';

import 'package:flowx/flowx.dart';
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

  Future<void> start(String tripId) async {
    emit(ManifestInitial(tripId));

    final stream = _repository.watchManifest(tripId);
    await _subscription?.cancel();
    _subscription = stream.listen(_onManifest);
    await refresh();
  }

  Future<void> refresh() async {
    await _repository
        .refreshManifest(state.tripId)
        .catchError((error, _) =>_onRefreshFailure(Failure.from(error)))
        .collect((summary) {
          if (summary.hasChanges) {
            _showUpdate(summary);
          }
        });
  }

  void dismissUpdate() {
    _showUpdate(ManifestUpdateSummary.none);
  }

  void openBoarding(String tripId) {
    final current = state;
    final manifest = current is ManifestLoaded ? current.manifest : null;
    emit(ManifestBoardingRequested(
      tripId,
      previous: current,
      stopName: manifest?.currentStop?.name ?? '',
      boardedCount: manifest?.stopBoarded ?? 0,
      totalCount: manifest?.stopTotal ?? 0,
    ));
    _reset();
  }

  void openStopDeparture(String tripId) {
    emit(ManifestStopDepartureRequested(tripId, previous: state));
    _reset();
  }

  void openSyncQueue() {
    emit(ManifestSyncQueueRequested(state.tripId, previous: state));
    _reset();
  }

  void _reset() {
    final current = state;
    if (current is ManifestNavigationRequested) {
      emit(current.previous);
    }
  }

  void _onManifest(ManifestEntity manifest) {
    final current = state;
    final update = switch (current) {
      ManifestLoaded() => current.update,
      ManifestInitial() => current.update,
      _ => ManifestUpdateSummary.none,
    };
    emit(ManifestLoaded(current.tripId, manifest: manifest, update: update));
  }

  void _showUpdate(ManifestUpdateSummary summary) {
    final current = state;
    switch (current) {
      case ManifestLoaded():
        emit(current.copyWith(update: summary));
      case ManifestInitial():
        emit(ManifestInitial(current.tripId, update: summary));
      default:
        break;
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
