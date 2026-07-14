import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:dio/io.dart' as dio_io;
import 'package:get/get.dart' hide Response;
import '../services/storage_service.dart';
import '../routes/app_routes.dart';
import 'api_endpoints.dart';

class ApiService extends GetxService {
  static ApiService get to => Get.find<ApiService>();

  static const String baseUrl = 'http://72.61.242.107:3000/api/v1';

  late final dio.Dio _dio;

  static const String _accessTokenKey = 'api_access_token';
  static const String _refreshTokenKey = 'api_refresh_token';

  @override
  void onInit() {
    super.onInit();
    _initDio();
  }

  void _initDio() {
    _dio = dio.Dio(
      dio.BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ),
    );

    if (!GetPlatform.isWeb) {
      _dio.httpClientAdapter = dio_io.IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
          return client;
        },
      );
    }

    _dio.interceptors.add(
      dio.QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = _getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          _logRequest(options);
          handler.next(options);
        },
        onResponse: (response, handler) {
          _logResponse(response);
          handler.next(response);
        },
        onError: (error, handler) async {
          _logError(error);
          if (error.response?.statusCode == 401) {
            final refreshed = await _tryRefreshToken();
            if (refreshed) {
              final opts = error.requestOptions;
              opts.headers['Authorization'] = 'Bearer ${_getAccessToken()}';
              try {
                final response = await _dio.fetch(opts);
                return handler.resolve(response);
              } catch (e, s) {
                print('Error inside token refresh: $e');
                print('Stacktrace: $s');
                _handleUnauthorized();
                return handler.reject(error);
              }
            } else {
              _handleUnauthorized();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  void _handleUnauthorized() {
    clearTokens();
    if (Get.currentRoute != AppRoutes.employeeLogin) {
      Get.offAllNamed(AppRoutes.employeeLogin);
    }
  }

  String? _getAccessToken() {
    final storage = Get.find<StorageService>();
    return storage.getString(_accessTokenKey);
  }

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    final storage = Get.find<StorageService>();
    await storage.setString(_accessTokenKey, accessToken);
    await storage.setString(_refreshTokenKey, refreshToken);
  }

  Future<void> clearTokens() async {
    final storage = Get.find<StorageService>();
    await storage.remove(_accessTokenKey);
    await storage.remove(_refreshTokenKey);
  }

  Future<bool> _tryRefreshToken() async {
    try {
      final storage = Get.find<StorageService>();
      final refreshToken = storage.getString(_refreshTokenKey);
      if (refreshToken == null || refreshToken.isEmpty) return false;

      final refreshDio = dio.Dio(dio.BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ));

      if (!GetPlatform.isWeb) {
        refreshDio.httpClientAdapter = dio_io.IOHttpClientAdapter(
          createHttpClient: () {
            final client = HttpClient();
            client.badCertificateCallback =
                (X509Certificate cert, String host, int port) => true;
            return client;
          },
        );
      }

      final response = await refreshDio.post(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        await saveTokens(
            data['accessToken'], data['refreshToken'] ?? refreshToken);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<dio.Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) {
    return _dio.get(path, queryParameters: queryParameters, options: options);
  }

  Future<dio.Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) {
    return _dio.post(path,
        data: data, queryParameters: queryParameters, options: options);
  }

  Future<dio.Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) {
    return _dio.put(path,
        data: data, queryParameters: queryParameters, options: options);
  }

  Future<dio.Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) {
    return _dio.delete(path,
        data: data, queryParameters: queryParameters, options: options);
  }

  Future<dio.Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) {
    return _dio.patch(path,
        data: data, queryParameters: queryParameters, options: options);
  }

  Future<dio.Response> postFormData(
    String path, {
    required dio.FormData formData,
    dio.Options? options,
  }) {
    return _dio.post(
      path,
      data: formData,
      options: options ?? dio.Options(contentType: 'multipart/form-data'),
    );
  }

  Future<dio.Response> putFormData(
    String path, {
    required dio.FormData formData,
  }) {
    return _dio.put(
      path,
      data: formData,
      options: dio.Options(contentType: 'multipart/form-data'),
    );
  }

  void _logRequest(dio.RequestOptions options) {
    print(
        '┌────────────────────────────────────────────────────────────────────────');
    print('│ 🚀 [REQUEST] ${options.method} ➔ ${options.uri}');
    print(
        '├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄');
    if (options.headers.isNotEmpty) {
      print('│ Headers: ${options.headers}');
    }
    if (options.queryParameters.isNotEmpty) {
      print('│ Query Params: ${options.queryParameters}');
    }
    if (options.data != null) {
      if (options.data is dio.FormData) {
        final formData = options.data as dio.FormData;
        final fields =
            formData.fields.map((e) => '${e.key}: ${e.value}').join(', ');
        final files = formData.files
            .map((e) => '${e.key}: ${e.value.filename}')
            .join(', ');
        print('│ Body (FormData): Fields: [$fields] Files: [$files]');
      } else {
        print('│ Body: ${options.data}');
      }
    }
    print(
        '└────────────────────────────────────────────────────────────────────────');
  }

  void _logResponse(dio.Response response) {
    print(
        '┌────────────────────────────────────────────────────────────────────────');
    print(
        '│ ✅ [RESPONSE ${response.statusCode}] ${response.requestOptions.method} ➔ ${response.requestOptions.uri}');
    print(
        '├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄');
    print('│ Data: ${response.data}');
    print(
        '└────────────────────────────────────────────────────────────────────────');
  }

  void _logError(dio.DioException error) {
    final response = error.response;
    print(
        '┌────────────────────────────────────────────────────────────────────────');
    print(
        '│ ❌ [ERROR ${response?.statusCode ?? "CONNECTION"}] ${error.requestOptions.method} ➔ ${error.requestOptions.uri}');
    print(
        '├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄');
    print('│ Message: ${error.message}');
    if (response?.data != null) {
      print('│ Response Body: ${response?.data}');
    }
    if (error.error != null) {
      print('│ Error Detail: ${error.error}');
    }
    print(
        '└────────────────────────────────────────────────────────────────────────');
  }
}
