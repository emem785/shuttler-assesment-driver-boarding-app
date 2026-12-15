import 'package:dio/dio.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/manifest_local_datasource.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/manifest_remote_datasource.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/impl/manifest_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/impl/manifest_local_datasource_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';

void main() {
  group('Manifest datasources', () {
    test('ManifestLocalDataSourceImpl implements ManifestLocalDataSource', () {
      final db = openTestDb();
      addTearDown(db.close);
      final dataSource = ManifestLocalDataSourceImpl(db);

      expect(dataSource, isA<ManifestLocalDataSource>());
    });

    test('ManifestRemoteDataSource implements ManifestRemoteDataSource', () {
      final dataSource = ManifestRemoteDataSourceImpl(Dio());

      expect(dataSource, isA<ManifestRemoteDataSource>());
    });
  });
}
