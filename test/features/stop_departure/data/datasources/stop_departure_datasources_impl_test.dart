import 'package:dio/dio.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/stop_departure_local_datasource.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/stop_departure_remote_datasource.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/impl/stop_departure_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/impl/stop_departure_local_datasource_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';

void main() {
  group('StopDeparture datasources', () {
    test('StopDepartureLocalDataSourceImpl implements StopDepartureLocalDataSource', () {
      final db = openTestDb();
      addTearDown(db.close);
      final dataSource = StopDepartureLocalDataSourceImpl(db);

      expect(dataSource, isA<StopDepartureLocalDataSource>());
    });

    test(
      'StopDepartureRemoteDataSource implements StopDepartureRemoteDataSource',
      () {
        final dataSource = StopDepartureRemoteDataSourceImpl(Dio());

        expect(dataSource, isA<StopDepartureRemoteDataSource>());
      },
    );
  });
}
