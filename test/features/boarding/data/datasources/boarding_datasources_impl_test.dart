import 'package:dio/dio.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/boarding_local_datasource.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/boarding_remote_datasource.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_local_datasource_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';

void main() {
  group('Boarding datasources', () {
    test('BoardingLocalDataSourceImpl implements BoardingLocalDataSource', () {
      final db = openTestDb();
      addTearDown(db.close);
      final dataSource = BoardingLocalDataSourceImpl(db);

      expect(dataSource, isA<BoardingLocalDataSource>());
    });

    test('BoardingRemoteDataSource implements BoardingRemoteDataSource', () {
      final dataSource = BoardingRemoteDataSourceImpl(Dio());

      expect(dataSource, isA<BoardingRemoteDataSource>());
    });
  });
}
