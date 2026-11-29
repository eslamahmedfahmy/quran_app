import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/utills/errors/failure.dart';

DioException _error(DioExceptionType type, {Response? response}) =>
    DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: type,
      response: response,
    );

void main() {
  test('timeouts map to readable messages', () {
    expect(
      ServiceFailure.fromDioError(_error(DioExceptionType.connectionTimeout))
          .errorMessage,
      contains('Connection timeout'),
    );
    expect(
      ServiceFailure.fromDioError(_error(DioExceptionType.receiveTimeout))
          .errorMessage,
      contains('Receive timeout'),
    );
  });

  test('connection error means no internet', () {
    expect(
      ServiceFailure.fromDioError(_error(DioExceptionType.connectionError))
          .errorMessage,
      'No Internet Connection',
    );
  });

  test('bad responses map by status code', () {
    Response r(int code, [dynamic data]) => Response(
      requestOptions: RequestOptions(path: '/x'),
      statusCode: code,
      data: data,
    );
    String msg(Response r) => ServiceFailure.fromDioError(
      _error(DioExceptionType.badResponse, response: r),
    ).errorMessage;

    expect(msg(r(404)), contains('404'));
    expect(msg(r(500)), contains('Internal server error'));
    expect(
      msg(
        r(400, {
          'error': {'message': 'bad input'},
        }),
      ),
      'bad input',
    );
    // A 400 without the expected body must not crash.
    expect(msg(r(400, 'plain text')), contains('rejected'));
  });
}
