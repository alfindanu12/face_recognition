import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_models.dart';

class ApiService {
  // Prefer `--dart-define=API_BASE_URL=...` when building.
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String _resolveBaseUrl() {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl;
    }

    if (kIsWeb) {
      // When running the Flutter web app locally, the backend is typically on
      // the same machine.
      return 'http://localhost:8000';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Works for the Android emulator. Physical devices should override this.
        return 'http://10.0.2.2:8000';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return 'http://localhost:8000';
      default:
        return 'http://127.0.0.1:8000';
    }
  }

  static String get _baseUrl => _resolveBaseUrl();

  late final Dio _dio;

  ApiService() {
    if (kDebugMode) {
      debugPrint('ApiService base URL: $_baseUrl');
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: false,
        responseBody: true,
        error: true,
      ),
    );
  }

  Future<bool> checkHealth() async {
    try {
      final res = await _dio.get('/health');
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<UserModel>> getUsers() async {
    final res = await _dio.get('/users');
    final List data = res.data['users'] as List;
    return data
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<RegisterResponse> registerFace({
    required String name,
    required String email,
    required Uint8List imageBytes,
    String filename = 'face.jpg',
  }) async {
    final formData = FormData.fromMap({
      'name': name,
      'email': email,
      'image': MultipartFile.fromBytes(
        imageBytes,
        filename: filename,
      ),
    });

    try {
      final res = await _dio.post('/register', data: formData);
      return RegisterResponse.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<RecognizeResponse> recognizeFace({
    required Uint8List imageBytes,
    String filename = 'face.jpg',
  }) async {
    final formData = FormData.fromMap({
      'image': MultipartFile.fromBytes(
        imageBytes,
        filename: filename,
      ),
    });

    try {
      final res = await _dio.post('/recognize', data: formData);
      return RecognizeResponse.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteUser(int userId) async {
    try {
      await _dio.delete('/users/$userId');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    final setupHint = kIsWeb
        ? 'Make sure the backend is running on $_baseUrl and reachable from the browser.'
        : (_baseUrl.contains('127.0.0.1') ||
                _baseUrl.contains('localhost') ||
                _baseUrl.contains('10.0.2.2')
            ? 'If you are testing on a physical Android device, replace API_BASE_URL with your PC/laptop LAN IP, for example http://192.168.1.10:8000.'
            : 'Check that the backend is reachable from this device.');

    if (e.response != null) {
      final data = e.response!.data;
      final detail = data is Map && data['detail'] != null
          ? data['detail']
          : data?.toString() ?? 'Unknown server error';
      return Exception('Server error ${e.response!.statusCode}: $detail');
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception(
          'Connection timed out while contacting $_baseUrl. $setupHint');
    }

    if (e.type == DioExceptionType.connectionError) {
      return Exception(
        'Cannot reach the server at $_baseUrl.\n'
        '$setupHint',
      );
    }

    return Exception('Network error: ${e.message}\n$setupHint');
  }
}
