import 'package:flutter_bloc/flutter_bloc.dart';

import 'boarding_state.dart';

class BoardingCubit extends Cubit<BoardingState> {
  BoardingCubit() : super(const BoardingInitial());
}
