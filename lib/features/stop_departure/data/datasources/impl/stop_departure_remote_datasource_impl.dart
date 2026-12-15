import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../stop_departure_remote_datasource.dart';

part 'stop_departure_remote_datasource_impl.g.dart';

@RestApi()
abstract class StopDepartureRemoteDataSourceImpl implements StopDepartureRemoteDataSource {
  factory StopDepartureRemoteDataSourceImpl(Dio dio, {String? baseUrl}) =
      _StopDepartureRemoteDataSourceImpl;

}
