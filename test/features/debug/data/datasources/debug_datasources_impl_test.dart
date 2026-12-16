import 'package:dio/dio.dart';
import 'package:driver_boarding_app/core/network/simulated_connectivity.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/debug_local_datasource.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/debug_remote_datasource.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/impl/debug_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/impl/debug_local_datasource_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_connectivity.dart';

void main() {
  group('Debug datasources', () {
    test('DebugLocalDataSourceImpl implements DebugLocalDataSource', () {
      final dataSource = DebugLocalDataSourceImpl(
        SimulatedConnectivity(delegate: FakeConnectivity()),
      );

      expect(dataSource, isA<DebugLocalDataSource>());
    });

    test('DebugRemoteDataSource implements DebugRemoteDataSource', () {
      final dataSource = DebugRemoteDataSourceImpl(Dio());

      expect(dataSource, isA<DebugRemoteDataSource>());
    });
  });
}
