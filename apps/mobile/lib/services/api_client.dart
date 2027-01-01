import 'package:dio/dio.dart';
import 'api_config.dart';

// Lớp tạo và quản lý đối tượng Dio dùng chung để gọi Flask REST API (slearning-web).
class ApiClient {
  // Lưu tạm JWT trong phiên chạy hiện tại (không lưu mật khẩu người dùng)
  static String? _authToken;
  static bool _interceptorAttached = false;

  static String? get authToken => _authToken;
  static bool get hasToken => _authToken != null && _authToken!.isNotEmpty;

  // Khởi tạo Dio với baseUrl tự chọn theo môi trường (Web / Android Emulator)
  static final Dio dio = _createDio();

  static Dio _createDio() {
    final instance = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );
    _attachAuthInterceptor(instance);
    return instance;
  }

  // Gắn interceptor tự xóa token nếu request có JWT bị server trả 401 (hết hạn / không hợp lệ)
  static void _attachAuthInterceptor(Dio instance) {
    if (_interceptorAttached) return;
    _interceptorAttached = true;
    instance.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (hasToken) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401 && hasToken) {
            clearAuthToken();
          }
          handler.next(error);
        },
      ),
    );
  }

  // Gắn token vào header Authorization sau khi người dùng đăng nhập
  static void setAuthToken(String token) {
    _authToken = token;
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // Xóa token khi người dùng đăng xuất hoặc phiên hết hạn
  static void clearAuthToken() {
    _authToken = null;
    dio.options.headers.remove('Authorization');
  }
}
