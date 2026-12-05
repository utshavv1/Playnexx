
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

// ==========================================
// PLAYNEX BACKEND CONFIGURATION
// ==========================================

// Physical Android phone (same Wi-Fi as laptop)
//
// Run using:
// flutter run --dart-define=API_BASE_URL=http://192.168.18.169:8080
//
// Android emulator uses:
// http://10.0.2.2:8080

const String kApiBase = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.18.169:8080',
);

// Avoid printing sensitive URL query parameters.
String safeApiUrl(RequestOptions options) {
  final uri = options.uri;
  return '${uri.origin}${uri.path}';
}

// ==========================================
// CUSTOM API EXCEPTION
// ==========================================

class ApiException implements Exception {
  final int? status;
  final String message;

  ApiException(this.message, [this.status]);

  @override
  String toString() => message;
}

// ==========================================
// CENTRAL API CLIENT
// ==========================================

class Api {
  Api._();

  static final Api i = Api._();

  final _store = const FlutterSecureStorage();

  void Function()? onUnauthorized;

  // Last successful backend message.
  String? lastMessage;

  // ========================================
  // DIO CONFIGURATION
  // ========================================

  late final Dio dio = Dio(
    BaseOptions(
      baseUrl: '$kApiBase/api',

      connectTimeout: const Duration(seconds: 15),

      receiveTimeout: const Duration(seconds: 25),

      headers: {
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(
    InterceptorsWrapper(

      // ====================================
      // REQUEST INTERCEPTOR
      // ====================================

      onRequest: (options, handler) async {
        if (kDebugMode) {
          debugPrint(
            'PLAYNEX REQUEST: '
                '${options.method} '
                '${safeApiUrl(options)}',
          );
        }

        try {
          final token = await _store.read(
            key: 'jwt',
          );

          if (token != null) {
            options.headers['Authorization'] =
            'Bearer $token';
          }

          handler.next(options);
        } catch (error) {
          handler.reject(
            DioException(
              requestOptions: options,
              error: error,
            ),
          );
        }
      },

      // ====================================
      // SUCCESS RESPONSE INTERCEPTOR
      // ====================================

      onResponse: (response, handler) {
        if (kDebugMode) {
          debugPrint(
            'PLAYNEX SUCCESS: '
                '${response.statusCode} '
                '${safeApiUrl(response.requestOptions)}',
          );
        }

        handler.next(response);
      },

      // ====================================
      // ERROR RESPONSE INTERCEPTOR
      // ====================================

      onError: (error, handler) {
        if (kDebugMode) {
          debugPrint(
            'PLAYNEX API ERROR: '
                '${error.response?.statusCode}',
          );

          debugPrint(
            'METHOD: '
                '${error.requestOptions.method}',
          );

          debugPrint(
            'URL: '
                '${safeApiUrl(error.requestOptions)}',
          );

          debugPrint(
            'ERROR TYPE: ${error.type}',
          );
        }

        final hadToken = error
            .requestOptions.headers
            .containsKey('Authorization');

        if (error.response?.statusCode == 401 &&
            hadToken) {
          onUnauthorized?.call();
        }

        handler.next(error);
      },
    ),
  );

  // ========================================
  // TOKEN MANAGEMENT
  // ========================================

  Future<String?> token() {
    return _store.read(key: 'jwt');
  }

  Future<void> saveToken(String token) {
    return _store.write(
      key: 'jwt',
      value: token,
    );
  }

  Future<void> clearToken() {
    return _store.delete(key: 'jwt');
  }

  // ========================================
  // COMMON API REQUEST HANDLER
  // ========================================

  Future<dynamic> _run(
      Future<Response> Function() request,
      ) async {
    try {
      final response = await request();

      final body = response.data;

      if (body is Map) {
        lastMessage = body['message']?.toString();
      }

      // Backend response:
      // {
      //   "status": "success",
      //   "data": {...},
      //   "message": "..."
      // }

      if (body is Map &&
          body.containsKey('data')) {
        return body['data'];
      }

      return body;
    } on DioException catch (error) {
      throw _toException(error);
    }
  }

  // ========================================
  // GET REQUEST
  // ========================================

  Future<dynamic> get(
      String path, {
        Map<String, dynamic>? q,
      }) {
    return _run(
          () => dio.get(
        path,
        queryParameters: q,
      ),
    );
  }

  // ========================================
  // POST REQUEST
  // ========================================

  Future<dynamic> post(
      String path, {
        Object? body,
      }) {
    return _run(
          () => dio.post(
        path,
        data: body ?? {},
      ),
    );
  }

  // ========================================
  // PATCH REQUEST
  // ========================================

  Future<dynamic> patch(
      String path, {
        Object? body,
      }) {
    return _run(
          () => dio.patch(
        path,
        data: body ?? {},
      ),
    );
  }

  // ========================================
  // DELETE REQUEST
  // ========================================

  Future<dynamic> delete(String path) {
    return _run(
          () => dio.delete(path),
    );
  }

  // ========================================
  // MULTIPART FORM REQUEST
  // ========================================

  Future<dynamic> postForm(
      String path,
      FormData form,
      ) {
    return _run(
          () => dio.post(
        path,
        data: form,
      ),
    );
  }

  // ========================================
  // ERROR HANDLING
  // ========================================

  ApiException _toException(
      DioException error,
      ) {
    final code = error.response?.statusCode;
    final data = error.response?.data;

    // ======================================
    // SPECIAL 404 DEBUGGING
    // ======================================

    if (code == 404) {
      final method =
          error.requestOptions.method;

      final url =
      safeApiUrl(error.requestOptions);

      if (kDebugMode) {
        debugPrint(
          'PLAYNEX 404 NOT FOUND',
        );

        debugPrint(
          'FAILED METHOD: $method',
        );

        debugPrint(
          'FAILED URL: $url',
        );
      }

      return ApiException(
        '404 Not Found\n'
            'Method: $method\n'
            'URL: $url',
        404,
      );
    }

    // ======================================
    // BACKEND ERROR MESSAGES
    // ======================================

    if (data is Map &&
        data['message'] is String &&
        (data['message'] as String).isNotEmpty) {
      return ApiException(
        data['message'] as String,
        code,
      );
    }

    // ======================================
    // CONNECTION ERRORS
    // ======================================

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          'The server took too long to respond. '
              'Please try again.',
        );

      case DioExceptionType.connectionError:
        return ApiException(
          'Cannot reach the Playnex server. '
              'Check your Wi-Fi and backend connection.',
        );

      default:
        break;
    }

    // ======================================
    // HTTP ERROR STATUS CODES
    // ======================================

    switch (code) {
      case 400:
        return ApiException(
          'Invalid request.',
          code,
        );

      case 401:
        return ApiException(
          'Please sign in again.',
          code,
        );

      case 403:
        return ApiException(
          'You do not have permission to do that.',
          code,
        );

      case 409:
        return ApiException(
          'This conflicts with the current booking state.',
          code,
        );

      case 429:
        return ApiException(
          'Too many requests. Please wait a moment.',
          code,
        );
    }

    if (code != null && code >= 500) {
      return ApiException(
        'Server error. Please try again later.',
        code,
      );
    }

    return ApiException(
      'Something went wrong. Please try again.',
      code,
    );
  }
}

// ==========================================
// BACKEND ASSET URL
// ==========================================

// Example:
// /uploads/profiles/photo.webp

String assetUrl(String? path) {
  if (path == null || path.isEmpty) {
    return '';
  }

  if (path.startsWith('http')) {
    return path;
  }

  return '$kApiBase$path';
}

// ==========================================
// KHALTI / CHECKOUT URL HELPER
// ==========================================

// Convert backend localhost URLs to
// the configured API host.
// External Khalti URLs remain unchanged.

String fixCheckoutUrl(String url) {
  final uri = Uri.parse(url);

  if (uri.host == 'localhost' ||
      uri.host == '127.0.0.1') {
    final backend = Uri.parse(kApiBase);

    return uri.replace(
      host: backend.host,
      port: backend.hasPort
          ? backend.port
          : null,
    ).toString();
  }

  return url;
}
