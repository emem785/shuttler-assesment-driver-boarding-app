import 'package:flutter_bloc/flutter_bloc.dart';

import 'manifest_state.dart';

class ManifestCubit extends Cubit<ManifestState> {
  ManifestCubit() : super(const ManifestInitial());

  void openBoarding(String tripId) {
    emit(ManifestBoardingRequested(tripId));
  }

  void openSyncQueue() {
    emit(const ManifestSyncQueueRequested());
  }
}
