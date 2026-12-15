import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/sync_event_entity.dart';
import '../../domain/repositories/sync_repository.dart';
import 'sync_state.dart';

class SyncCubit extends Cubit<SyncState> {
  SyncCubit({required this._repository}) : super(const SyncInitial());

  final SyncRepository _repository;
  StreamSubscription<SyncSnapshot>? _snapshotSub;
  StreamSubscription<void>? _authSub;

  void start() {
    _authSub ??= _repository.authRequired.listen((_) => _onAuthRequired());
    _snapshotSub ??= _repository.watchSnapshot().listen(
      (snapshot) => emit(switch (state) {
        final SyncLoaded s => s.copyWith(snapshot: snapshot),
        _ => SyncLoaded(snapshot: snapshot),
      }),
    );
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

  void _onAuthRequired() {
    emit(switch (state) {
      final SyncLoaded s => s.copyWith(authRequired: true),
      _ => const SyncLoaded(snapshot: SyncSnapshot.empty, authRequired: true),
    });
  }

  @override
  Future<void> close() async {
    await _snapshotSub?.cancel();
    await _authSub?.cancel();
    return super.close();
  }
}
