import 'dart:io';

import 'package:dio/dio.dart';

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  /// Turns a [DioException] into a clear message based on its type.
  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('The connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.badResponse:
        return ApiException(_forStatus(e.response?.statusCode));
      case DioExceptionType.cancel:
        return const ApiException('The request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        if (e.error is SocketException) {
          return const ApiException('No internet connection.');
        }
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  static String _forStatus(int? code) {
    if (code == 401 || code == 403) {
      return 'Access denied. Check your GOAL API key.';
    }
    if (code == 404) return 'Nothing found for this request.';
    if (code == 429) return 'Daily request limit reached. Try again later.';
    if (code != null && code >= 500) {
      return 'Server error ($code). Please try again later.';
    }
    return 'Unexpected response from the server ($code).';
  }

  /// Message to show for any error thrown while loading data.
  static String messageOf(Object error) {
    if (error is ApiException) return error.message;
    if (error is DioException) return ApiException.fromDio(error).message;
    return 'Something went wrong. Please try again.';
  }

  @override
  String toString() => message;
}
