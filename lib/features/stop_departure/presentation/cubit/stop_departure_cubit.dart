import 'package:flutter_bloc/flutter_bloc.dart';

import 'stop_departure_state.dart';

class StopDepartureCubit extends Cubit<StopDepartureState> {
  StopDepartureCubit() : super(const StopDepartureInitial());
}
