import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/boarding/data/datasources/boarding_local_datasource.dart';
import '../../features/boarding/data/datasources/boarding_remote_datasource.dart';
import '../../features/boarding/data/datasources/impl/boarding_remote_datasource_impl.dart';
import '../../features/boarding/data/datasources/impl/boarding_local_datasource_impl.dart';
import '../../features/boarding/data/repositories/boarding_repository_impl.dart';
import '../../features/boarding/domain/repositories/boarding_repository.dart';
import '../../features/debug/data/datasources/debug_local_datasource.dart';
import '../../features/debug/data/datasources/debug_remote_datasource.dart';
import '../../features/debug/data/datasources/impl/debug_remote_datasource_impl.dart';
import '../../features/debug/data/datasources/impl/debug_local_datasource_impl.dart';
import '../../features/debug/data/repositories/debug_repository_impl.dart';
import '../../features/debug/domain/repositories/debug_repository.dart';
import '../../features/manifest/data/datasources/impl/manifest_local_datasource_impl.dart';
import '../../features/manifest/data/datasources/manifest_local_datasource.dart';
import '../../features/manifest/data/datasources/impl/manifest_remote_datasource_impl.dart';
import '../../features/manifest/data/datasources/manifest_remote_datasource.dart';
import '../../features/manifest/data/repositories/manifest_repository_impl.dart';
import '../../features/manifest/domain/repositories/manifest_repository.dart';
import '../../features/stop_departure/data/datasources/impl/stop_departure_local_datasource_impl.dart';
import '../../features/stop_departure/data/datasources/stop_departure_local_datasource.dart';
import '../../features/stop_departure/data/datasources/stop_departure_remote_datasource.dart';
import '../../features/stop_departure/data/datasources/impl/stop_departure_remote_datasource_impl.dart';
import '../../features/stop_departure/data/repositories/stop_departure_repository_impl.dart';
import '../../features/stop_departure/domain/repositories/stop_departure_repository.dart';
import '../../features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import '../../features/sync/data/datasources/sync_local_datasource.dart';
import '../../features/sync/data/datasources/sync_remote_datasource.dart';
import '../../features/sync/data/datasources/impl/sync_remote_datasource_impl.dart';
import '../../features/sync/data/repositories/sync_repository_impl.dart';
import '../../features/sync/data/engine/sync_service.dart';
import '../../features/sync/domain/repositories/sync_repository.dart';
import '../database/app_database.dart';
import '../network/dio_client.dart';
import '../network/error_interceptor.dart';
import '../network/refresh_signals.dart';
import '../network/simulated_connectivity.dart';
import '../network/simulated_offline_interceptor.dart';

final GetIt _getIt = GetIt.instance;

void configureDependencies({
  AppDatabase Function()? openDatabase,
  Interceptor? mockInterceptor,
}) {
  _registerCore(openDatabase ?? AppDatabase.new, mockInterceptor);
  _registerManifestFeature();
  _registerBoardingFeature();
  _registerStopDepartureFeature();
  _registerSyncFeature();
  _registerDebugFeature();
}

Future<void> resetDependencies({bool dispose = true}) {
  return _getIt.reset(dispose: dispose);
}

void _registerCore(
  AppDatabase Function() openDatabase,
  Interceptor? mockInterceptor,
) {
  _getIt
    ..registerLazySingleton<SimulatedConnectivity>(
      SimulatedConnectivity.new,
      dispose: (connectivity) => connectivity.dispose(),
    )
    ..registerLazySingleton<RefreshSignals>(
      () => RefreshSignals(connectivity: _getIt<SimulatedConnectivity>()),
    )
    ..registerLazySingleton<DioClient>(
      () => DioClient(
        interceptors: [
          SimulatedOfflineInterceptor(_getIt<SimulatedConnectivity>()),
          ?mockInterceptor,
          ErrorInterceptor(),
          LogInterceptor(),
        ],
      ),
    )
    ..registerLazySingleton<AppDatabase>(
      openDatabase,
      dispose: (db) => db.close(),
    );
}

void _registerManifestFeature() {
  _getIt
    ..registerLazySingleton<ManifestLocalDataSource>(
      () => ManifestLocalDataSourceImpl(_getIt<AppDatabase>()),
    )
    ..registerLazySingleton<ManifestRemoteDataSource>(
      () => ManifestRemoteDataSourceImpl(_getIt<DioClient>().dio),
    )
    ..registerLazySingleton<ManifestRepository>(
      () => ManifestRepositoryImpl(
        remoteDataSource: _getIt<ManifestRemoteDataSource>(),
        localDataSource: _getIt<ManifestLocalDataSource>(),
      ),
    );
}

void _registerBoardingFeature() {
  _getIt
    ..registerLazySingleton<BoardingLocalDataSource>(
      () => BoardingLocalDataSourceImpl(_getIt<AppDatabase>()),
    )
    ..registerLazySingleton<BoardingRemoteDataSource>(
      () => BoardingRemoteDataSourceImpl(_getIt<DioClient>().dio),
    )
    ..registerLazySingleton<BoardingRepository>(
      () => BoardingRepositoryImpl(
        remoteDataSource: _getIt<BoardingRemoteDataSource>(),
        localDataSource: _getIt<BoardingLocalDataSource>(),
      ),
    );
}

void _registerStopDepartureFeature() {
  _getIt
    ..registerLazySingleton<StopDepartureLocalDataSource>(
      () => StopDepartureLocalDataSourceImpl(_getIt<AppDatabase>()),
    )
    ..registerLazySingleton<StopDepartureRemoteDataSource>(
      () => StopDepartureRemoteDataSourceImpl(_getIt<DioClient>().dio),
    )
    ..registerLazySingleton<StopDepartureRepository>(
      () => StopDepartureRepositoryImpl(
        remoteDataSource: _getIt<StopDepartureRemoteDataSource>(),
        localDataSource: _getIt<StopDepartureLocalDataSource>(),
      ),
    );
}

void _registerSyncFeature() {
  _getIt
    ..registerLazySingleton<SyncLocalDataSource>(
      () => SyncLocalDataSourceImpl(_getIt<AppDatabase>()),
    )
    ..registerLazySingleton<SyncRemoteDataSource>(
      () => SyncRemoteDataSourceImpl(_getIt<DioClient>().dio),
    )
    ..registerSingleton<SyncService>(
      SyncService(
        local: _getIt<SyncLocalDataSource>(),
        remote: _getIt<SyncRemoteDataSource>(),
        connectivity: _getIt<SimulatedConnectivity>(),
      )..start(),
      dispose: (service) => service.dispose(),
    )
    ..registerLazySingleton<SyncRepository>(
      () => SyncRepositoryImpl(
        localDataSource: _getIt<SyncLocalDataSource>(),
        syncService: _getIt<SyncService>(),
      ),
    );
}

void _registerDebugFeature() {
  _getIt
    ..registerLazySingleton<DebugLocalDataSource>(
      () => DebugLocalDataSourceImpl(_getIt<SimulatedConnectivity>()),
    )
    ..registerLazySingleton<DebugRemoteDataSource>(
      () => DebugRemoteDataSourceImpl(_getIt<DioClient>().dio),
    )
    ..registerLazySingleton<DebugRepository>(
      () => DebugRepositoryImpl(
        remoteDataSource: _getIt<DebugRemoteDataSource>(),
        localDataSource: _getIt<DebugLocalDataSource>(),
      ),
    );
}
