import 'package:dio/dio.dart';

/// GOAL API key. Pass it at run time instead of hard-coding it:
///   flutter run --dart-define=GOAL_API_KEY=your_key
const String goalApiKey = String.fromEnvironment(
  'GOAL_API_KEY',
  defaultValue:
      'gapi_f8530cb486ae78143e0fe8765362c3fe1c59e96bf2bd15b6f76f750c7c66ac32',
);

class DioHelper {
  DioHelper._();

  static late final Dio _dio;

  static void init() {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://api.goal-api.com',
      headers: {'Authorization': 'Bearer $goalApiKey'},
      receiveDataWhenStatusError: true,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));
  }

  static Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? params,
  }) {
    return _dio.get<dynamic>(path, queryParameters: params);
  }
}
