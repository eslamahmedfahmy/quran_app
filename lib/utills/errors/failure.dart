import 'package:dio/dio.dart';

abstract class Failure {
  final String errorMessage;

  Failure(this.errorMessage);
}

class ServiceFailure extends Failure {
  ServiceFailure(super.errorMessage);

  factory ServiceFailure.fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.connectionTimeout:
        return ServiceFailure('Connection timeout with ApiServer');
      case DioExceptionType.sendTimeout:
        return ServiceFailure('Send timeout with ApiServer');
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ServiceFailure('Receive timeout with ApiServer');
      case DioExceptionType.badResponse:
        return ServiceFailure.fromResponse(
          dioError.response?.statusCode ?? 0,
          dioError.response?.data,
        );
      case DioExceptionType.cancel:
        return ServiceFailure('Request to ApiServer was canceled');
      case DioExceptionType.connectionError:
        return ServiceFailure('No Internet Connection');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        if ((dioError.message ?? '').contains('SocketException')) {
          return ServiceFailure('No Internet Connection');
        }
        return ServiceFailure('Unexpected Error, Please try again!');
    }
  }

  factory ServiceFailure.fromResponse(int statusCode, dynamic response) {
    if (statusCode == 400 || statusCode == 401 || statusCode == 403) {
      return ServiceFailure(_apiMessage(response));
    } else if (statusCode == 404) {
      return ServiceFailure(
        'Your request was not found (404), please try later.',
      );
    } else if (statusCode == 500) {
      return ServiceFailure('Internal server error, please try later');
    } else {
      return ServiceFailure('There was an error, please try again');
    }
  }

  static String _apiMessage(dynamic response) {
    try {
      return response['error']['message'].toString();
    } catch (_) {
      return 'Request was rejected, please try again';
    }
  }
}
