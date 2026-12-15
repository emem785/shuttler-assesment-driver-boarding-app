import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../debug_remote_datasource.dart';

part 'debug_remote_datasource_impl.g.dart';

@RestApi()
abstract class DebugRemoteDataSourceImpl implements DebugRemoteDataSource {
  factory DebugRemoteDataSourceImpl(Dio dio, {String? baseUrl}) =
      _DebugRemoteDataSourceImpl;

}
