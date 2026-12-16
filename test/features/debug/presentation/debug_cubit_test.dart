import 'package:bloc_test/bloc_test.dart';
import 'package:driver_boarding_app/core/network/simulated_connectivity.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/impl/debug_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/impl/debug_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/debug/data/repositories/debug_repository_impl.dart';
import 'package:driver_boarding_app/features/debug/presentation/cubit/debug_cubit.dart';
import 'package:driver_boarding_app/features/debug/presentation/cubit/debug_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_connectivity.dart';

void main() {
  late SimulatedConnectivity connectivity;

  DebugCubit build() {
    return DebugCubit(
      repository: DebugRepositoryImpl(
        remoteDataSource: DebugRemoteDataSourceImpl(Dio()),
        localDataSource: DebugLocalDataSourceImpl(connectivity),
      ),
    );
  }

  setUp(() {
    connectivity = SimulatedConnectivity(delegate: FakeConnectivity());
  });

  test('starts with the current connection setting', () async {
    await connectivity.setOnline(false);

    expect(build().state, const DebugConnection(online: false));
  });

  blocTest<DebugCubit, DebugState>(
    'switches the connection off and on',
    build: build,
    act: (cubit) async {
      await cubit.setOnline(false);
      await cubit.setOnline(true);
    },
    expect: () => const [
      DebugConnection(online: false),
      DebugConnection(online: true),
    ],
    verify: (_) {
      expect(connectivity.isOnline, isTrue);
    },
  );
}
