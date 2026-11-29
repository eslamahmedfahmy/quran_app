import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around Dio with a simple offline cache.
///
/// Every successful GET response body is stored in SharedPreferences under
/// the full request URL. If a later GET fails because of a network problem
/// (no connection, timeout, ...), the cached body for the same URL is
/// returned instead and [lastResponseFromCache] is set to true.
class DioHelper {
  static late Dio dio;
  static const String cachePrefix = 'api_cache:';

  /// True when the most recent [getData] call was answered from the cache.
  static bool lastResponseFromCache = false;

  static void init({Dio? client}) {
    dio =
        client ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 30),
            receiveDataWhenStatusError: true,
          ),
        );
  }

  static Future<Response> getData({
    required String url,
    Map<String, dynamic>? query,
  }) async {
    final key = '$cachePrefix${_fullUrl(url, query)}';
    try {
      final response = await dio.get(url, queryParameters: query);
      lastResponseFromCache = false;
      await _store(key, response.data);
      return response;
    } on DioException catch (e) {
      if (_isNetworkProblem(e)) {
        final cached = await _read(key);
        if (cached != null) {
          lastResponseFromCache = true;
          debugPrint('Serving cached response for $url');
          return Response(
            requestOptions: e.requestOptions,
            data: cached,
            statusCode: 200,
            extra: {'fromCache': true},
          );
        }
      }
      rethrow;
    }
  }

  static String _fullUrl(String url, Map<String, dynamic>? query) {
    if (query == null || query.isEmpty) return url;
    return Uri.parse(url).replace(queryParameters: query).toString();
  }

  static bool _isNetworkProblem(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return true;
      case DioExceptionType.unknown:
        return e.response == null;
      default:
        return false;
    }
  }

  static Future<void> _store(String key, dynamic data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(data));
    } catch (e) {
      // A full or unavailable cache must never break a successful request.
      debugPrint('Could not write cache: $e');
    }
  }

  static Future<dynamic> _read(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      return raw == null ? null : jsonDecode(raw);
    } catch (e) {
      debugPrint('Could not read cache: $e');
      return null;
    }
  }
}
