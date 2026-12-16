import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:driver_boarding_app/core/di/locator.dart';
import 'package:driver_boarding_app/core/network/dio_client.dart';

class FixtureHttpAdapter implements HttpClientAdapter {
  FixtureHttpAdapter(this.fixtureByPath);

  final Map<RegExp, String> fixtureByPath;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    for (final entry in fixtureByPath.entries) {
      if (entry.key.hasMatch(options.uri.toString())) {
        final body = File('mock_response/${entry.value}').readAsStringSync();
        return ResponseBody.fromString(
          body,
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }
    }
    return ResponseBody.fromString('{}', 404);
  }

  @override
  void close({bool force = false}) {}
}

void stubApiWithMockResponses() {
  Locator.get<DioClient>().dio.httpClientAdapter = FixtureHttpAdapter({
    RegExp(r'/v1/driver/trips/[^/]+/manifest'): 'manifest/success.json',
    RegExp(r'/v1/driver/trips/[^/]+/events'): 'events/accepted.json',
  });
}
