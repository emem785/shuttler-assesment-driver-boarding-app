import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../manifest_remote_datasource.dart';

part 'manifest_remote_datasource_impl.g.dart';

@RestApi()
abstract class ManifestRemoteDataSourceImpl implements ManifestRemoteDataSource {
  factory ManifestRemoteDataSourceImpl(Dio dio, {String? baseUrl}) =
      _ManifestRemoteDataSourceImpl;

}
