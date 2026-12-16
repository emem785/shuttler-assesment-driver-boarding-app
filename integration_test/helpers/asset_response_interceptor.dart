import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

class AssetResponseInterceptor extends Interceptor {
  static final _assetByPath = {
    RegExp(r'/v1/driver/trips/[^/]+/manifest'):
        'mock_response/manifest/success.json',
    RegExp(r'/v1/driver/trips/[^/]+/events'):
        'mock_response/events/accepted.json',
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    for (final entry in _assetByPath.entries) {
      if (entry.key.hasMatch(options.uri.path)) {
        final body = await rootBundle.loadString(entry.value);
        handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: jsonDecode(body),
          ),
        );
        return;
      }
    }
    handler.reject(
      DioException(
        requestOptions: options,
        message: 'No asset response for ${options.uri.path}',
      ),
    );
  }
}
