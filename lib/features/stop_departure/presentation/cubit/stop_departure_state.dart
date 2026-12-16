import 'package:equatable/equatable.dart';

import '../../domain/entities/stop_departure_entity.dart';

sealed class StopDepartureState extends Equatable {
  const StopDepartureState();

  @override
  List<Object?> get props {
    return [];
  }
}

final class StopDepartureInitial extends StopDepartureState {
  const StopDepartureInitial();
}

final class StopDepartureReady extends StopDepartureState {
  const StopDepartureReady({
    required this.departure,
    required this.selectedIds,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final StopDepartureEntity departure;
  final Set<String> selectedIds;
  final bool isSubmitting;
  final String? errorMessage;

  int get noShowCount {
    return selectedIds.length;
  }

  bool isSelected(String bookingId) {
    return selectedIds.contains(bookingId);
  }

  StopDepartureReady copyWith({
    Set<String>? selectedIds,
    bool? isSubmitting,
    String? Function()? errorMessage,
  }) {
    return StopDepartureReady(
      departure: departure,
      selectedIds: selectedIds ?? this.selectedIds,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
    );
  }

  @override
  List<Object?> get props {
    return [departure, selectedIds, isSubmitting, errorMessage];
  }
}

final class StopDepartureLoadFailure extends StopDepartureState {
  const StopDepartureLoadFailure(this.message);

  final String message;

  @override
  List<Object?> get props {
    return [message];
  }
}

final class StopDepartureCompleted extends StopDepartureState {
  const StopDepartureCompleted();
}

final class StopDepartureDismissed extends StopDepartureState {
  const StopDepartureDismissed();
}
