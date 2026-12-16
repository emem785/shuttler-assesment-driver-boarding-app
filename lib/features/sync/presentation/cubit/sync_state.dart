import 'package:equatable/equatable.dart';

import '../../domain/entities/sync_event_entity.dart';

sealed class SyncState extends Equatable {
  const SyncState();

  @override
  List<Object?> get props {
    return [];
  }
}

final class SyncInitial extends SyncState {
  const SyncInitial();
}

final class SyncLoaded extends SyncState {
  const SyncLoaded({required this.snapshot, required this.online});

  final SyncSnapshot snapshot;
  final bool online;

  @override
  List<Object?> get props {
    return [snapshot, online];
  }
}
