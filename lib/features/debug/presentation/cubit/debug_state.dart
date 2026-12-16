import 'package:equatable/equatable.dart';

sealed class DebugState extends Equatable {
  const DebugState();

  @override
  List<Object?> get props {
    return [];
  }
}

final class DebugConnection extends DebugState {
  const DebugConnection({required this.online});

  final bool online;

  @override
  List<Object?> get props {
    return [online];
  }
}
