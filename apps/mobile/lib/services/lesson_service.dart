import 'package:dio/dio.dart';
import '../models/lesson_model.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'auth_service.dart';

// ===============================================================
// SERVICE GỌI API BÀI HỌC & TIẾN ĐỘ HỌC TẬP CHO HỌC VIÊN (USER)
// - GET  /api/lessons/<id>          : xem nội dung, video_url, tiến độ bài học
// - POST /api/lessons/<id>/complete : đánh dấu hoàn thành bài học (idempotent)
// ===============================================================
class LessonService {
  // Dùng instance chung để dễ thay thế bằng FakeLessonService khi chạy flutter test
  static LessonService instance = LessonService();

  final Dio _dio;

  LessonService({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  // Lấy nội dung chi tiết bài học thật từ Flask Backend (yêu cầu JWT USER đã đăng ký khóa)
  Future<LessonModel> getLessonDetail(int lessonId) async {
    try {
      final response = await _dio.get(ApiConfig.lessonDetail(lessonId));
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawLesson = body['lesson'];
      if (rawLesson is! Map) {
        throw ApiException('Phản hồi bài học từ máy chủ không hợp lệ.');
      }
      return LessonModel.fromJson(Map<String, dynamic>.from(rawLesson));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // Đánh dấu hoàn thành bài học cho USER hiện tại (JWT tự đính kèm qua ApiClient)
  Future<String> completeLesson(int lessonId) async {
    try {
      final response = await _dio.post(ApiConfig.completeLesson(lessonId));
      final body = Map<String, dynamic>.from(response.data as Map);
      return (body['message'] ?? 'Bài học đã được đánh dấu hoàn thành.')
          .toString();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // ===============================================================
  // CÁC API QUẢN TRỊ BÀI HỌC DÀNH CHO ADMIN
  // - GET    /api/admin/courses/<course_id>/lessons
  // - POST   /api/admin/courses/<course_id>/lessons
  // - PUT    /api/admin/lessons/<lesson_id>
  // - DELETE /api/admin/lessons/<lesson_id>
  // ===============================================================

  Future<List<LessonModel>> getAdminLessons(int courseId) async {
    try {
      final response = await _dio.get(ApiConfig.adminCourseLessons(courseId));
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawLessons = body['lessons'];
      if (rawLessons is! List) return [];
      final list = rawLessons
          .whereType<Map>()
          .map((item) => LessonModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      list.sort((a, b) => a.lessonOrder.compareTo(b.lessonOrder));
      return list;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  Future<LessonModel> createAdminLesson({
    required int courseId,
    required String title,
    required String content,
    String? videoUrl,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.adminCourseLessons(courseId),
        data: {
          'title': title,
          'content': content,
          'video_url': videoUrl,
        },
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawLesson = body['lesson'];
      if (rawLesson is! Map) {
        throw ApiException('Phản hồi thêm bài học không hợp lệ.');
      }
      return LessonModel.fromJson(Map<String, dynamic>.from(rawLesson));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  Future<LessonModel> updateAdminLesson({
    required int lessonId,
    String? title,
    String? content,
    String? videoUrl,
    bool updateVideoUrl = false,
    int? position,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (title != null) payload['title'] = title;
      if (content != null) payload['content'] = content;
      if (updateVideoUrl) payload['video_url'] = videoUrl;
      if (position != null) payload['position'] = position;

      final response = await _dio.put(
        ApiConfig.adminLessonDetail(lessonId),
        data: payload,
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawLesson = body['lesson'];
      if (rawLesson is! Map) {
        throw ApiException('Phản hồi cập nhật bài học không hợp lệ.');
      }
      return LessonModel.fromJson(Map<String, dynamic>.from(rawLesson));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  Future<void> deleteAdminLesson(int lessonId) async {
    try {
      await _dio.delete(ApiConfig.adminLessonDetail(lessonId));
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
