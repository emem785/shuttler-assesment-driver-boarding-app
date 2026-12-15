import 'package:flutter_bloc/flutter_bloc.dart';

import 'debug_state.dart';

class DebugCubit extends Cubit<DebugState> {
  DebugCubit() : super(const DebugInitial());
}
