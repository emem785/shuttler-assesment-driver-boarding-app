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
    try {
      final departure = await _repository.loadDeparture(tripId);
      if (isClosed) {
        return;
      }
      if (departure == null) {
        emit(const StopDepartureLoadFailure('No stop to leave'));
        return;
      }
      emit(
        StopDepartureReady(
          departure: departure,
          selectedIds: {for (final r in departure.unboarded) r.bookingId},
        ),
      );
    } catch (error) {
      if (isClosed) {
        return;
      }
      emit(
        StopDepartureLoadFailure(
          Failure.from(error).message ?? 'Could not load this stop',
        ),
      );
    }
  }

  void toggleRider(String bookingId) {
    final current = state;
    if (current is! StopDepartureReady || current.isSubmitting) {
      return;
    }
    final selected = {...current.selectedIds};
    if (!selected.add(bookingId)) {
      selected.remove(bookingId);
    }
    emit(current.copyWith(selectedIds: selected, errorMessage: () => null));
  }

  Future<void> confirm() async {
    final current = state;
    if (current is! StopDepartureReady || current.isSubmitting) {
      return;
    }
    final submitting = current.copyWith(
      isSubmitting: true,
      errorMessage: () => null,
    );
    emit(submitting);
    try {
      await _repository.leaveStop(
        tripId: _tripId,
        stopId: current.departure.stopId,
        noShowBookingIds: current.selectedIds,
      );
      if (isClosed) {
        return;
      }
      _request(const StopDepartureCompleted(), restoreTo: submitting);
    } catch (error) {
      if (isClosed) {
        return;
      }
      emit(
        current.copyWith(
          isSubmitting: false,
          errorMessage: () {
            return Failure.from(error).message ?? 'Could not leave this stop';
          },
        ),
      );
    }
  }

  void cancel() {
    final current = state;
    if (current is StopDepartureReady && current.isSubmitting) {
      return;
    }
    _request(const StopDepartureDismissed(), restoreTo: current);
  }

  void _request(
    StopDepartureState request, {
    required StopDepartureState restoreTo,
  }) {
    emit(request);
    emit(restoreTo);
  }
}
