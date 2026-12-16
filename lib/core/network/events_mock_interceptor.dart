import 'package:dio/dio.dart';

class EventsMockInterceptor extends Interceptor {
  EventsMockInterceptor(this._mock);

  static final _eventsPath = RegExp(r'/v1/driver/trips/[^/]+/events');

  final Interceptor _mock;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_eventsPath.hasMatch(options.uri.path)) {
      _mock.onRequest(options, handler);
      return;
    }
    _mock.onRequest(options, _EventsMockHandler(options, handler));
  }
}

class _EventsMockHandler extends RequestInterceptorHandler {
  _EventsMockHandler(this._options, this._handler);

  final RequestOptions _options;
  final RequestInterceptorHandler _handler;

  @override
  void next(RequestOptions requestOptions) {
    _handler.next(requestOptions);
  }

  @override
  void resolve(
    Response response, [
    bool callFollowingResponseInterceptor = false,
  ]) {
    _handler.resolve(
      _withSentEventIds(response),
      callFollowingResponseInterceptor,
    );
  }

  @override
  void reject(
    DioException error, [
    bool callFollowingErrorInterceptor = false,
  ]) {
    _handler.reject(error, true);
  }

  Response _withSentEventIds(Response response) {
    final body = response.data;
    if (body is! Map) return response;

    final results = body['results'];
    if (results is! List || results.isEmpty) return response;

    final sentIds = _sentEventIds();
    final namesSentEvent = results.any((result) {
      return result is Map && sentIds.contains(result['event_id']);
    });
    if (namesSentEvent) return response;

    final template = results.first;
    if (template is! Map) return response;

    response.data = <String, dynamic>{
      ...body,
      'results': [
        for (final id in sentIds)
          <String, dynamic>{...template, 'event_id': id},
      ],
    };
    return response;
  }

  List<Object?> _sentEventIds() {
    final body = _options.data;
    if (body is! Map) return const [];

    final events = body['events'];
    if (events is! List) return const [];

    return [
      for (final event in events)
        if (event is Map) event['event_id'],
    ];
  }
}
