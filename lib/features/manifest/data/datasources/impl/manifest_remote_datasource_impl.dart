import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../models/manifest_model.dart';
import '../manifest_remote_datasource.dart';

part 'manifest_remote_datasource_impl.g.dart';

@RestApi()
abstract class ManifestRemoteDataSourceImpl implements ManifestRemoteDataSource {
  factory ManifestRemoteDataSourceImpl(Dio dio, {String? baseUrl}) =
      _ManifestRemoteDataSourceImpl;

  @override
  @GET('/v1/driver/trips/{tripId}/manifest')
  Future<ManifestModel> fetchManifest(@Path('tripId') String tripId);
}
