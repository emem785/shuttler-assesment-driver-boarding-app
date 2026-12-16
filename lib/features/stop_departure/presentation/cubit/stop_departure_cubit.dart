import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/stop_departure_repository.dart';
import 'stop_departure_state.dart';

class StopDepartureCubit extends Cubit<StopDepartureState> {
  StopDepartureCubit({required this._repository})
    : super(const StopDepartureInitial());

  final StopDepartureRepository _repository;

  String _tripId = '';

  Future<void> start(String tripId) async {
    _tripId = tripId;
    if (state is! StopDepartureInitial) {
      emit(const StopDepartureInitial());
    }
    _emitIfOpen(await _load(tripId));
  }

  void toggleRider(String bookingId) {
    final ready = _editableState;
    if (ready == null) {
      return;
    }
    final selected = ready.isSelected(bookingId)
        ? ready.selectedIds.difference({bookingId})
        : {...ready.selectedIds, bookingId};
    emit(ready.copyWith(selectedIds: selected, errorMessage: () => null));
  }

  Future<void> confirm() async {
    final ready = _editableState;
    if (ready == null) {
      return;
    }

    final submitting = ready.copyWith(
      isSubmitting: true,
      errorMessage: () => null,
    );
    emit(submitting);

    try {
      await _repository.leaveStop(
        tripId: _tripId,
        stopId: ready.departure.stopId,
        noShowBookingIds: ready.selectedIds,
      );
      _request(const StopDepartureCompleted(), restoreTo: submitting);
    } catch (error) {
      final message = _messageFrom(error, 'Could not leave this stop');
      _emitIfOpen(ready.copyWith(errorMessage: () => message));
    }
  }

  void cancel() {
    final current = state;
    if (current is StopDepartureReady && current.isSubmitting) {
      return;
    }
    _request(const StopDepartureDismissed(), restoreTo: current);
  }

  StopDepartureReady? get _editableState {
    final current = state;
    if (current is StopDepartureReady && !current.isSubmitting) {
      return current;
    }
    return null;
  }

  Future<StopDepartureState> _load(String tripId) async {
    try {
      final departure = await _repository.loadDeparture(tripId);
      if (departure == null) {
        return const StopDepartureLoadFailure('No stop to leave');
      }
      return StopDepartureReady(
        departure: departure,
        selectedIds: {for (final r in departure.unboarded) r.bookingId},
      );
    } catch (error) {
      return StopDepartureLoadFailure(
        _messageFrom(error, 'Could not load this stop'),
      );
    }
  }

  String _messageFrom(Object error, String fallback) {
    return Failure.from(error).message ?? fallback;
  }

  void _request(
    StopDepartureState request, {
    required StopDepartureState restoreTo,
  }) {
    _emitIfOpen(request);
    _emitIfOpen(restoreTo);
  }

  void _emitIfOpen(StopDepartureState next) {
    if (!isClosed) {
      emit(next);
    }
  }
}
