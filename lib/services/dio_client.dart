import 'dart:io';
import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_service.dart';

class DioClient {
  static final log = Logger('DioClient');

  // Get the correct localhost URL based on platform
  static String getBaseUrl() {
    // Get base URL from environment variable
    String? baseUrl = dotenv.env['BASE_URL'];
    
    if (baseUrl != null && baseUrl.isNotEmpty) {
      // If BASE_URL contains localhost, replace with correct IP based on platform
      if (baseUrl.contains('localhost') || baseUrl.contains('127.0.0.1')) {
        // Android emulator needs 10.0.2.2 to access host machine's localhost
        if (Platform.isAndroid) {
          baseUrl = baseUrl.replaceAll('localhost', '10.0.2.2');
          baseUrl = baseUrl.replaceAll('127.0.0.1', '10.0.2.2');
        }
      }
      return baseUrl;
    }
    
    // Fallback to default if BASE_URL not set
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3030';
    } else {
      return 'http://127.0.0.1:3030';
    }
  }

  static Dio createDio({String? baseUrl}) {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl ?? getBaseUrl(),
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
    ));

    // Add interceptor for logging and auth
    dio.interceptors.add(InterceptorsWrapper(
      onError: (DioException error, ErrorInterceptorHandler handler) {
        // Log all errors
        log.severe('Dio Error: ${error.type}');
        log.severe('Error Message: ${error.message}');
        if (error.response != null) {
          log.severe('Status Code: ${error.response?.statusCode}');
          log.severe('Response Data: ${error.response?.data}');
        }
        log.severe('Request URL: ${error.requestOptions.uri}');
        log.severe('Request Method: ${error.requestOptions.method}');
        
        // Continue with error handling
        handler.next(error);
      },
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) async {
        log.info('Request: ${options.method} ${options.uri}');
        log.info('Request Data: ${options.data}');
        
        // Add custom headers
        options.headers['x-origin'] = 'sekian';
        options.headers['x-origin-type'] = 'ADMIN';
        
        // Add Authorization Bearer token if exists
        final token = await AuthService.getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
          log.info('Added Authorization header with token $token');
        } else {
          log.info('No token found, skipping Authorization header');
        }
        
        handler.next(options);
      },
      onResponse: (Response response, ResponseInterceptorHandler handler) {
        log.info('Response: ${response.statusCode} ${response.data}');
        handler.next(response);
      },
    ));

    return dio;
  }
}
