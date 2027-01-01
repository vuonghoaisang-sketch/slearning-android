import 'package:dio/dio.dart';
import '../data/sample_data.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'api_config.dart';

// Ngoại lệ chuẩn cho lỗi gọi API (có kèm HTTP statusCode để xử lý 401 hết hạn phiên)
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

// Service gọi Flask REST API dùng chung cho xác thực (login, register, me, logout, change-password).
class AuthService {
  // Dùng instance chung để dễ thay thế bằng FakeAuthService khi chạy flutter test
  static AuthService instance = AuthService();

  final Dio _dio;

  AuthService({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  // Kiểm tra Flask API có đang hoạt động không (GET /api/health)
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await _dio.get(ApiConfig.health);
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Đăng ký tài khoản học viên mới (POST /api/auth/register)
  // Lưu ý: Backend không trả JWT khi đăng ký nên không tự đăng nhập ở hàm này.
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.register,
        data: {
          'full_name': fullName.trim(),
          'email': email.trim(),
          'password': password,
        },
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      final userJson = body['user'];
      if (userJson is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(userJson));
      }
      throw ApiException('Phản hồi đăng ký từ máy chủ không hợp lệ.');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Đăng nhập, lưu JWT vào ApiClient và trả về UserModel (POST /api/auth/login)
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.login,
        data: {
          'email': email.trim(),
          'password': password,
        },
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      final accessToken = body['access_token'];
      final userJson = body['user'];

      if (accessToken is! String || accessToken.isEmpty || userJson is! Map) {
        throw ApiException('Phản hồi đăng nhập từ máy chủ không hợp lệ.');
      }

      ApiClient.setAuthToken(accessToken);
      final user = UserModel.fromJson(Map<String, dynamic>.from(userJson));
      SampleData.currentUser = user;
      return user;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Lấy thông tin tài khoản hiện tại bằng JWT (GET /api/auth/me)
  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get(ApiConfig.me);
      final body = Map<String, dynamic>.from(response.data as Map);
      final userJson = body['user'];
      if (userJson is Map) {
        final user = UserModel.fromJson(Map<String, dynamic>.from(userJson));
        SampleData.currentUser = user;
        return user;
      }
      throw ApiException('Không đọc được thông tin tài khoản từ máy chủ.');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        logout();
      }
      throw _handleDioError(e);
    }
  }

  // Đổi mật khẩu cho người dùng đang đăng nhập (PUT /api/auth/change-password)
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.put(
        ApiConfig.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      return (body['message'] ?? 'Đổi mật khẩu thành công.').toString();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        logout();
      }
      throw _handleDioError(e);
    }
  }

  // Đăng xuất: xóa JWT khỏi ApiClient và xóa thông tin phiên hiện tại
  void logout() {
    ApiClient.clearAuthToken();
    SampleData.currentUser = null;
  }

  // Hàm phụ lấy thông báo lỗi tiếng Việt dễ hiểu từ DioException
  ApiException _handleDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    if (responseData is Map) {
      if (responseData['error'] != null &&
          responseData['error'].toString().trim().isNotEmpty) {
        return ApiException(
          responseData['error'].toString(),
          statusCode: statusCode,
        );
      }
      if (responseData['message'] != null &&
          responseData['message'].toString().trim().isNotEmpty) {
        return ApiException(
          responseData['message'].toString(),
          statusCode: statusCode,
        );
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ApiException(
        'Kết nối tới máy chủ quá lâu. Vui lòng thử lại.',
        statusCode: statusCode,
      );
    }

    return ApiException(
      'Không thể kết nối tới Flask API (${ApiConfig.baseUrl}).',
      statusCode: statusCode,
    );
  }
}
