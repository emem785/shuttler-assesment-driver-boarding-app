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
  const SyncLoaded({required this.snapshot, this.authRequired = false});

  final SyncSnapshot snapshot;

  final bool authRequired;

  SyncLoaded copyWith({SyncSnapshot? snapshot, bool? authRequired}) {
    return SyncLoaded(
      snapshot: snapshot ?? this.snapshot,
      authRequired: authRequired ?? this.authRequired,
    );
  }

  @override
  List<Object?> get props {
    return [snapshot, authRequired];
  }
}
