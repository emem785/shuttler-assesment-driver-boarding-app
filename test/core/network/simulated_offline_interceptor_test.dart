import 'package:dio/dio.dart';
import 'package:driver_boarding_app/core/error/failures.dart';
import 'package:driver_boarding_app/core/network/error_interceptor.dart';
import 'package:driver_boarding_app/core/network/simulated_connectivity.dart';
import 'package:driver_boarding_app/core/network/simulated_offline_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_connectivity.dart';

void main() {
  late SimulatedConnectivity connectivity;
  late Dio dio;

  setUp(() {
    connectivity = SimulatedConnectivity(delegate: FakeConnectivity());
    dio = Dio()
      ..interceptors.addAll([
        SimulatedOfflineInterceptor(connectivity),
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(Response(requestOptions: options, data: 'ok'));
          },
        ),
        ErrorInterceptor(),
      ]);
  });

  test('lets requests through while switched on', () async {
    final response = await dio.get<String>('https://example.test/manifest');

    expect(response.data, 'ok');
  });

  test('fails requests as a network failure while switched off', () async {
    await connectivity.setOnline(false);

    await expectLater(
      dio.get<String>('https://example.test/manifest'),
      throwsA(
        isA<DioException>().having(
          (e) => e.error,
          'error',
          isA<NetworkFailure>(),
        ),
      ),
    );
  });
}
