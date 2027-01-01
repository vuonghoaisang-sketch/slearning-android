# Đặc tả dự án Slearning Android (PROJECT_SPEC)

## 1. Giới thiệu chung

**Slearning** là ứng dụng bán khóa học và học trực tuyến trên nền tảng **Android**, được xây dựng bằng **Flutter** theo tiêu chí **giao diện đẹp, màu đơn hài hòa (không Gradient), code cơ bản, dễ đọc và dễ giải thích** phục vụ đồ án sinh viên.

## 2. Kiến trúc chung của hệ thống

| Thành phần | Công nghệ | Nơi lưu trữ |
| --- | --- | --- |
| Website | HTML, CSS, JavaScript | Repository `slearning-web` |
| Ứng dụng Android | Flutter + Dart + Dio | Repository `slearning-android` (`apps/mobile/`) |
| Backend dùng chung | Flask REST API | Repository `slearning-web` |
| Cơ sở dữ liệu dùng chung | PostgreSQL | Repository `slearning-web` |

Nguyên tắc bắt buộc:
- Repository `slearning-android` **chỉ chứa ứng dụng di động Flutter**, không tạo Backend hoặc Database riêng.
- Android giao tiếp với hệ thống qua Flask REST API dùng chung với Website.
- Không sử dụng kiến trúc nhiều tầng phức tạp hoặc state management nâng cao (như Provider, Bloc, Riverpod).
- Không thêm package không cần thiết.

## 3. Quy tắc giao diện

- Phong cách hiện đại, gọn gàng, phù hợp ứng dụng học trực tuyến.
- **Tuyệt đối không sử dụng Gradient** (`LinearGradient`, `RadialGradient`, `SweepGradient`).
- Chỉ sử dụng màu đơn (Solid Color) thống nhất qua `lib/constants/app_colors.dart`.
- Ưu tiên các widget Flutter cơ bản: `Scaffold`, `AppBar`, `Container`, `Padding`, `SizedBox`, `Row`, `Column`, `Expanded`, `SingleChildScrollView`, `ListView`, `GridView`, `Card`, `ListTile`, `Text`, `TextField`, `ElevatedButton`, `Icon`, `Image`, `BottomNavigationBar`, `AlertDialog`.

## 4. Vai trò và chức năng

### 4.1. Học viên (`USER`)
1. Màn hình khởi đầu (`SplashScreen`).
2. Đăng ký tài khoản và đăng nhập.
3. Xem danh sách khóa học (có ô tìm kiếm cơ bản theo tên/mô tả trên dữ liệu hiện có).
4. Xem chi tiết khóa học (ảnh bìa, mô tả, giá, danh sách bài học).
5. Đăng ký / mua khóa học (thanh toán giả lập Mockup có hộp thoại xác nhận).
6. Xem danh sách khóa học đã đăng ký kèm tiến độ học.
7. Xem nội dung bài học, khu vực video và đánh dấu hoàn thành bài học.
8. Xem thông tin tài khoản và đăng xuất.

### 4.2. Quản trị viên (`ADMIN`)
1. Đăng nhập tài khoản Admin.
2. Xem danh sách khóa học.
3. Thêm khóa học mới (`CourseFormScreen`).
4. Chỉnh sửa thông tin khóa học (`CourseFormScreen`).
5. Xóa khóa học (có hộp thoại xác nhận `AlertDialog`).
6. Xem tài khoản và đăng xuất.

### 4.3. Ngoài phạm vi (KHÔNG triển khai)
- Giỏ hàng.
- Lọc nâng cao nhiều tiêu chí phức tạp.
- Chat / nhắn tin.
- Đánh giá, bình luận, xếp hạng sao.
- Thông báo đẩy (Push Notification).
- Thanh toán thật (VNPay, MoMo, Stripe, ...).

## 5. Cấu trúc mã nguồn Flutter (`apps/mobile/lib/`)

- `constants/app_colors.dart` — bảng màu đơn dùng chung toàn ứng dụng.
- `data/sample_data.dart` — dữ liệu mẫu (`UserModel`, `CourseModel`, `LessonModel`) tương thích cấu trúc JSON định hướng của Flask API.
- `models/` — `user_model.dart`, `course_model.dart`, `lesson_model.dart`.
- `services/` — `api_config.dart`, `api_client.dart` (Dio), `auth_service.dart` (chờ kết nối Flask API ở giai đoạn sau).
- `widgets/` — `course_card.dart` (thẻ hiển thị khóa học dùng chung).
- `screens/` — gồm:
  - `splash_screen.dart`
  - `login_screen.dart`
  - `register_screen.dart`
  - `main_nav_screen.dart` (khung `BottomNavigationBar` 3 tab cho học viên)
  - `course_list_screen.dart`
  - `course_detail_screen.dart`
  - `my_courses_screen.dart`
  - `lesson_screen.dart`
  - `profile_screen.dart`
  - `admin_dashboard_screen.dart`
  - `course_form_screen.dart`
- `main.dart` — cấu hình `ThemeData` (màu đơn, không Gradient) và khởi chạy `SplashScreen`.

## 6. Lộ trình tiếp theo

1. Chốt danh sách endpoint, request/response JSON và cơ chế xác thực của Flask REST API trong `slearning-web`.
2. Kết nối đăng ký, đăng nhập và phân quyền `USER`/`ADMIN` với Flask API.
3. Kết nối danh sách khóa học, chi tiết khóa học, bài học, đăng ký khóa học và tiến độ học với Flask API.
4. Kết nối CRUD khóa học cho `ADMIN` với Flask API.
5. Kiểm thử end-to-end trên Android Emulator cùng Flask API và PostgreSQL.
