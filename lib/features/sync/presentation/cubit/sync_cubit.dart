import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/sync_event_entity.dart';
import '../../domain/repositories/sync_repository.dart';
import 'sync_state.dart';

class SyncCubit extends Cubit<SyncState> {
  SyncCubit({required this._repository}) : super(const SyncInitial());

  final SyncRepository _repository;
  StreamSubscription<SyncSnapshot>? _snapshotSub;
  StreamSubscription<bool>? _onlineSub;
  SyncSnapshot? _snapshot;
  bool _online = true;

  void start() {
    _snapshotSub ??= _repository.watchSnapshot().listen((snapshot) {
      _snapshot = snapshot;
      _publish();
    });
    _onlineSub ??= _repository.watchOnline().listen((online) {
      _online = online;
      _publish();
    });
  }

  void _publish() {
    final snapshot = _snapshot;
    if (snapshot == null) {
      return;
    }
    emit(SyncLoaded(snapshot: snapshot, online: _online));
  }

  void syncNow() {
    _repository.syncNow();
  }

  Future<void> retryFailed(int id) {
    return _repository.retryFailed(id);
  }

  Future<void> discardFailed(int id) {
    return _repository.discardFailed(id);
  }

  @override
  Future<void> close() async {
    await _snapshotSub?.cancel();
    await _onlineSub?.cancel();
    return super.close();
  }
}
