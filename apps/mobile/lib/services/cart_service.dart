import 'package:dio/dio.dart';
import '../models/course_model.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'auth_service.dart';

// ===============================================================
// SERVICE GỌI API GIỎ HÀNG & XÁC NHẬN ĐĂNG KÝ CHO HỌC VIÊN (USER)
// - GET    /api/cart             : lấy danh sách khóa học thật trong giỏ
// - POST   /api/cart             : thêm khóa học vào giỏ (chặn trùng / đã đăng ký)
// - DELETE /api/cart/<course_id> : xóa khóa học khỏi giỏ
// - POST   /api/cart/checkout    : xác nhận đăng ký -> tạo Enrollment trong PostgreSQL
// ===============================================================
class CartService {
  // Dùng instance chung để dễ thay thế bằng FakeCartService khi chạy flutter test
  static CartService instance = CartService();

  final Dio _dio;

  CartService({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  // Lấy toàn bộ khóa học đang có trong giỏ hàng của USER hiện tại
  Future<List<CourseModel>> getCart() async {
    try {
      final response = await _dio.get(ApiConfig.cart);
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawItems = body['items'];
      if (rawItems is! List) {
        return [];
      }
      final result = <CourseModel>[];
      for (final item in rawItems) {
        if (item is Map && item['course'] is Map) {
          result.add(
            CourseModel.fromJson(
              Map<String, dynamic>.from(item['course'] as Map),
            ),
          );
        }
      }
      return result;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // Thêm khóa học vào giỏ hàng
  Future<String> addToCart(int courseId) async {
    try {
      final response = await _dio.post(
        ApiConfig.cart,
        data: {'course_id': courseId},
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      return (body['message'] ?? 'Đã thêm khóa học vào giỏ hàng.').toString();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // Xóa khóa học khỏi giỏ hàng
  Future<String> removeFromCart(int courseId) async {
    try {
      final response = await _dio.delete(ApiConfig.removeCartItem(courseId));
      final body = Map<String, dynamic>.from(response.data as Map);
      return (body['message'] ?? 'Đã xóa khóa học khỏi giỏ hàng.').toString();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // Xác nhận đăng ký các khóa học đã chọn trong giỏ (Backend tạo Enrollment & xóa khỏi giỏ)
  Future<List<int>> checkout({List<int>? courseIds}) async {
    try {
      final data = <String, dynamic>{};
      if (courseIds != null) {
        data['course_ids'] = courseIds;
      }
      final response = await _dio.post(
        ApiConfig.cartCheckout,
        data: data.isEmpty ? null : data,
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawIds = body['enrolled_course_ids'];
      if (rawIds is List) {
        return rawIds
            .map((e) => int.tryParse(e.toString()))
            .whereType<int>()
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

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
