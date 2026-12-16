import 'package:driver_boarding_app/core/di/dependency_registry.dart';
import 'package:driver_boarding_app/core/di/locator.dart';
import 'package:driver_boarding_app/core/network/dio_client.dart';
import 'package:driver_boarding_app/core/network/error_interceptor.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/boarding_local_datasource.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/boarding_remote_datasource.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/boarding/data/repositories/boarding_repository_impl.dart';
import 'package:driver_boarding_app/features/boarding/domain/repositories/boarding_repository.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/debug_local_datasource.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/debug_remote_datasource.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/impl/debug_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/debug/data/datasources/impl/debug_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/debug/data/repositories/debug_repository_impl.dart';
import 'package:driver_boarding_app/features/debug/domain/repositories/debug_repository.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/impl/manifest_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/manifest_local_datasource.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/manifest_remote_datasource.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/impl/manifest_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/manifest/data/repositories/manifest_repository_impl.dart';
import 'package:driver_boarding_app/features/manifest/domain/repositories/manifest_repository.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/impl/stop_departure_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/stop_departure_local_datasource.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/stop_departure_remote_datasource.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/impl/stop_departure_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/stop_departure/data/repositories/stop_departure_repository_impl.dart';
import 'package:driver_boarding_app/features/stop_departure/domain/repositories/stop_departure_repository.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/sync_local_datasource.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/sync_remote_datasource.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:driver_boarding_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_connectivity.dart';
import '../../helpers/test_db.dart';

void main() {
  setUp(stubConnectivityPlugin);

  tearDown(() async {
    await resetDependencies();
  });

  test(
    'configureDependencies registers core singletons resolved via Locator.get',
    () {
      configureDependencies(openDatabase: openTestDb);

      final interceptor = Locator.get<ErrorInterceptor>();
      final dioClient = Locator.get<DioClient>();

      expect(Locator.get<ErrorInterceptor>(), same(interceptor));
      expect(Locator.get<DioClient>(), same(dioClient));
      expect(dioClient.dio.interceptors, contains(interceptor));
    },
  );

  test(
    'configureDependencies registers all feature datasources and repositories',
    () {
      configureDependencies(openDatabase: openTestDb);

      expect(
        Locator.get<ManifestLocalDataSource>(),
        isA<ManifestLocalDataSourceImpl>(),
      );
      expect(
        Locator.get<ManifestRemoteDataSource>(),
        isA<ManifestRemoteDataSourceImpl>(),
      );
      expect(Locator.get<ManifestRepository>(), isA<ManifestRepositoryImpl>());

      expect(
        Locator.get<BoardingLocalDataSource>(),
        isA<BoardingLocalDataSourceImpl>(),
      );
      expect(
        Locator.get<BoardingRemoteDataSource>(),
        isA<BoardingRemoteDataSourceImpl>(),
      );
      expect(Locator.get<BoardingRepository>(), isA<BoardingRepositoryImpl>());

      expect(
        Locator.get<StopDepartureLocalDataSource>(),
        isA<StopDepartureLocalDataSourceImpl>(),
      );
      expect(
        Locator.get<StopDepartureRemoteDataSource>(),
        isA<StopDepartureRemoteDataSourceImpl>(),
      );
      expect(
        Locator.get<StopDepartureRepository>(),
        isA<StopDepartureRepositoryImpl>(),
      );

      expect(
        Locator.get<SyncLocalDataSource>(),
        isA<SyncLocalDataSourceImpl>(),
      );
      expect(
        Locator.get<SyncRemoteDataSource>(),
        isA<SyncRemoteDataSourceImpl>(),
      );
      expect(Locator.get<SyncRepository>(), isA<SyncRepositoryImpl>());

      expect(
        Locator.get<DebugLocalDataSource>(),
        isA<DebugLocalDataSourceImpl>(),
      );
      expect(
        Locator.get<DebugRemoteDataSource>(),
        isA<DebugRemoteDataSourceImpl>(),
      );
      expect(Locator.get<DebugRepository>(), isA<DebugRepositoryImpl>());
    },
  );

  test('resetDependencies clears registered dependencies', () async {
    configureDependencies(openDatabase: openTestDb);
    expect(Locator.get<DioClient>(), isA<DioClient>());

    await resetDependencies();

    expect(() => Locator.get<DioClient>(), throwsStateError);
  });
}
