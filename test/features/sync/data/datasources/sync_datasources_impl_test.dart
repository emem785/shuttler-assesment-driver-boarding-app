import 'package:dio/dio.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/sync_local_datasource.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/sync_remote_datasource.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';

void main() {
  group('Sync datasources', () {
    test('SyncLocalDataSourceImpl implements SyncLocalDataSource', () {
      final db = openTestDb();
      addTearDown(db.close);
      final dataSource = SyncLocalDataSourceImpl(db);

      expect(dataSource, isA<SyncLocalDataSource>());
    });

    test('SyncRemoteDataSource implements SyncRemoteDataSource', () {
      final dataSource = SyncRemoteDataSourceImpl(Dio());

      expect(dataSource, isA<SyncRemoteDataSource>());
    });
  });
}
