import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/boarding_entity.dart';
import '../../domain/repositories/boarding_repository.dart';
import 'boarding_state.dart';

class BoardingCubit extends Cubit<BoardingState> {
  BoardingCubit({required this._repository})
      : super(const BoardingReady());

  final BoardingRepository _repository;

  String _tripId = '';
  String _stopName = '';
  int _boardedCount = 0;
  int _totalCount = 0;
  Timer? _autoDismissTimer;

  String get stopName {
    return _stopName;
  }

  int get boardedCount {
    return _boardedCount;
  }

  int get totalCount {
    return _totalCount;
  }

  void start({
    required String tripId,
    required String stopName,
    required int boardedCount,
    required int totalCount,
  }) {
    _tripId = tripId;
    _stopName = stopName;
    _boardedCount = boardedCount;
    _totalCount = totalCount;
    emit(const BoardingReady());
  }

  Future<void> submitCode(String code) async {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty || state is BoardingProcessing) return;

    emit(const BoardingProcessing());

    final result = await _repository.boardByCode(
      tripId: _tripId,
      code: trimmed,
    );

    if (isClosed) return;
    emit(BoardingOutcome(result: result));

    if (result is BoardedResult) {
      _autoDismissTimer = Timer(
        const Duration(seconds: 1),
        dismissOutcome,
      );
    }
  }

  void dismissOutcome() {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;

    final current = state;
    BoardedResult? lastResult;

    if (current is BoardingOutcome && current.result is BoardedResult) {
      lastResult = current.result as BoardedResult;
      _boardedCount += 1;
    }

    emit(BoardingReady(lastResult: lastResult));
  }

  @override
  Future<void> close() async {
    _autoDismissTimer?.cancel();
    return super.close();
  }
}
