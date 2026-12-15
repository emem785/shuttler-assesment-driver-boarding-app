import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../boarding_remote_datasource.dart';

part 'boarding_remote_datasource_impl.g.dart';

@RestApi()
abstract class BoardingRemoteDataSourceImpl implements BoardingRemoteDataSource {
  factory BoardingRemoteDataSourceImpl(Dio dio, {String? baseUrl}) =
      _BoardingRemoteDataSourceImpl;

}
