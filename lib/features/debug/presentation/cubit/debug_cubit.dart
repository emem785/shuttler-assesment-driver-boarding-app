import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/debug_repository.dart';
import 'debug_state.dart';

class DebugCubit extends Cubit<DebugState> {
  DebugCubit({required this._repository})
    : super(DebugConnection(online: _repository.isOnline));

  final DebugRepository _repository;

  Future<void> setOnline(bool online) async {
    await _repository.setOnline(online);
    if (isClosed) return;
    emit(DebugConnection(online: _repository.isOnline));
  }
}
