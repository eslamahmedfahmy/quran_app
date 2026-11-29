import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Reads a JSON fixture from test/fixtures.
dynamic fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync());

/// A Dio adapter that answers from a handler instead of the network.
class FakeAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<String> requested = [];

  FakeAdapter(this.handler);

  /// Always answers 200 with [body] encoded as JSON.
  factory FakeAdapter.json(dynamic body) =>
      FakeAdapter((_) async => jsonResponse(body));

  /// Always fails like a device with no connection.
  factory FakeAdapter.offline() => FakeAdapter((o) async {
    throw DioException.connectionError(
      requestOptions: o,
      reason: 'offline (test)',
    );
  });

  static ResponseBody jsonResponse(dynamic body, {int status = 200}) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requested.add(options.uri.toString());
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

Dio dioWith(FakeAdapter adapter) => Dio()..httpClientAdapter = adapter;
