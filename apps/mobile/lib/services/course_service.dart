import 'package:dio/dio.dart';
import '../models/course_model.dart';
import '../models/lesson_model.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'auth_service.dart';

// Kết quả trả về từ API chi tiết khóa học (GET /api/courses/<id>)
class CourseDetailData {
  final CourseModel course;
  final List<LessonModel> lessons;

  const CourseDetailData({
    required this.course,
    required this.lessons,
  });
}

// ===============================================================
// SERVICE GỌI API KHÓA HỌC & ĐĂNG KÝ CHO HỌC VIÊN (USER)
// - GET  /api/courses            : danh sách khóa học công khai + tìm kiếm
// - GET  /api/courses/<id>       : chi tiết khóa học + metadata bài học
// - POST /api/courses/<id>/enroll: đăng ký khóa học (yêu cầu JWT USER)
// - GET  /api/my-courses         : danh sách khóa học đã đăng ký + tiến độ
// ===============================================================
class CourseService {
  // Dùng instance chung để dễ thay thế bằng FakeCourseService khi chạy flutter test
  static CourseService instance = CourseService();

  final Dio _dio;

  CourseService({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  // Lấy danh sách chủ đề khóa học thực tế từ PostgreSQL (GET /api/courses/topics)
  Future<List<String>> getTopics() async {
    try {
      final response = await _dio.get(ApiConfig.courseTopics);
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawTopics = body['topics'];
      if (rawTopics is! List) {
        return [];
      }
      return rawTopics
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Lấy danh sách khóa học PUBLISHED kèm tìm kiếm theo tên và lọc theo chủ đề
  Future<List<CourseModel>> getCourses({
    String search = '',
    String? topic,
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      final cleanSearch = search.trim();
      if (cleanSearch.isNotEmpty) {
        queryParams['search'] = cleanSearch;
      }
      final cleanTopic = (topic ?? '').trim();
      if (cleanTopic.isNotEmpty && cleanTopic.toLowerCase() != 'all') {
        queryParams['topic'] = cleanTopic;
      }

      final response = await _dio.get(
        ApiConfig.courses,
        queryParameters: queryParams,
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawCourses = body['courses'];
      if (rawCourses is! List) {
        return [];
      }
      return rawCourses
          .whereType<Map>()
          .map((item) => CourseModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Lấy chi tiết một khóa học PUBLISHED và danh sách metadata bài học (id, title, position)
  Future<CourseDetailData> getCourseDetail(int courseId) async {
    try {
      final response = await _dio.get(ApiConfig.courseDetail(courseId));
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawCourse = body['course'];
      if (rawCourse is! Map) {
        throw ApiException('Phản hồi chi tiết khóa học không hợp lệ.');
      }

      final courseMap = Map<String, dynamic>.from(rawCourse);
      final course = CourseModel.fromJson(courseMap);
      final rawLessons = courseMap['lessons'];
      final lessons = rawLessons is List
          ? rawLessons
              .whereType<Map>()
              .map(
                (item) => LessonModel.fromJson({
                  ...Map<String, dynamic>.from(item),
                  'course_id': course.id,
                }),
              )
              .toList()
          : <LessonModel>[];

      lessons.sort((a, b) => a.lessonOrder.compareTo(b.lessonOrder));
      return CourseDetailData(course: course, lessons: lessons);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Đăng ký khóa học cho người dùng USER hiện tại (JWT tự đính kèm bởi ApiClient)
  Future<String> enrollCourse(int courseId) async {
    try {
      final response = await _dio.post(ApiConfig.enrollCourse(courseId));
      final body = Map<String, dynamic>.from(response.data as Map);
      return (body['message'] ?? 'Đăng ký khóa học thành công.').toString();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // Lấy danh sách khóa học đã đăng ký của USER hiện tại kèm tiến độ thật từ DB
  Future<List<CourseModel>> getMyCourses() async {
    try {
      final response = await _dio.get(ApiConfig.myCourses);
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawCourses = body['courses'];
      if (rawCourses is! List) {
        return [];
      }
      return rawCourses
          .whereType<Map>()
          .map((item) => CourseModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // ===============================================================
  // CÁC API QUẢN TRỊ KHÓA HỌC DÀNH CHO ADMIN (/api/admin/courses)
  // ===============================================================

  // Lấy toàn bộ danh sách khóa học (DRAFT, PUBLISHED, ARCHIVED) từ PostgreSQL cho Admin
  Future<List<CourseModel>> getAdminCourses({
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final allCourses = <CourseModel>[];
      int currentPage = page;
      int totalPages = 1;

      do {
        final response = await _dio.get(
          ApiConfig.adminCourses,
          queryParameters: {
            'page': currentPage,
            'per_page': perPage,
          },
        );
        final body = Map<String, dynamic>.from(response.data as Map);
        final rawCourses = body['courses'];
        if (rawCourses is List) {
          allCourses.addAll(
            rawCourses
                .whereType<Map>()
                .map(
                  (item) => CourseModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                ),
          );
        }
        final pagination = body['pagination'];
        if (pagination is Map) {
          totalPages =
              int.tryParse((pagination['pages'] ?? 1).toString()) ?? 1;
        } else {
          totalPages = currentPage;
        }
        currentPage++;
      } while (currentPage <= totalPages);

      return allCourses;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // Tạo khóa học mới trong PostgreSQL (POST /api/admin/courses)
  Future<CourseModel> createAdminCourse({
    required String title,
    required String description,
    String? thumbnailUrl,
    String? topic,
    required double price,
    String status = 'Draft',
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.adminCourses,
        data: {
          'title': title,
          'description': description,
          'thumbnail': thumbnailUrl,
          'topic': topic,
          'price': price,
        },
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawCourse = body['course'];
      if (rawCourse is! Map) {
        throw ApiException('Phản hồi tạo khóa học không hợp lệ.');
      }
      var created = CourseModel.fromJson(Map<String, dynamic>.from(rawCourse));

      // Backend mặc định tạo với status = DRAFT; nếu Admin chọn Published / Archived thì cập nhật tiếp
      final apiStatus = _toApiStatus(status);
      if (apiStatus != 'DRAFT') {
        created = await updateAdminCourse(
          courseId: created.id,
          status: status,
        );
      }
      return created;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // Cập nhật thông tin khóa học trong PostgreSQL (PUT /api/admin/courses/<id>)
  Future<CourseModel> updateAdminCourse({
    required int courseId,
    String? title,
    String? description,
    String? thumbnailUrl,
    bool updateThumbnail = false,
    String? topic,
    bool updateTopic = false,
    double? price,
    String? status,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (title != null) payload['title'] = title;
      if (description != null) payload['description'] = description;
      if (updateThumbnail) payload['thumbnail'] = thumbnailUrl;
      if (updateTopic) payload['topic'] = topic;
      if (price != null) payload['price'] = price;
      if (status != null) payload['status'] = _toApiStatus(status);

      final response = await _dio.put(
        ApiConfig.adminCourseDetail(courseId),
        data: payload,
      );
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawCourse = body['course'];
      if (rawCourse is! Map) {
        throw ApiException('Phản hồi cập nhật khóa học không hợp lệ.');
      }
      return CourseModel.fromJson(Map<String, dynamic>.from(rawCourse));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  // Ẩn / lưu trữ mềm khóa học trong PostgreSQL (DELETE /api/admin/courses/<id> -> ARCHIVED)
  Future<CourseModel> archiveAdminCourse(int courseId) async {
    try {
      final response = await _dio.delete(ApiConfig.adminCourseDetail(courseId));
      final body = Map<String, dynamic>.from(response.data as Map);
      final rawCourse = body['course'];
      if (rawCourse is! Map) {
        throw ApiException('Phản hồi ẩn khóa học không hợp lệ.');
      }
      return CourseModel.fromJson(Map<String, dynamic>.from(rawCourse));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        AuthService.instance.logout();
      }
      throw _handleDioError(e);
    }
  }

  String _toApiStatus(String status) {
    final upper = status.trim().toUpperCase();
    if (upper == 'PUBLISHED') return 'PUBLISHED';
    if (upper == 'ARCHIVED') return 'ARCHIVED';
    return 'DRAFT';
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
