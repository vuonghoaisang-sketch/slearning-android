# Slearning Android

Ứng dụng bán khóa học và học trực tuyến trên Android (đồ án sinh viên), xây dựng bằng **Flutter**.

Mục tiêu của dự án là giữ **giao diện hiện đại, gọn gàng, chỉ dùng màu đơn (không Gradient)** cùng **code cơ bản, dễ đọc, dễ hiểu và dễ giải thích** khi bảo vệ đồ án.

> Ghi chú: Logo chữ **S** trên màn hình khởi đầu hiện là logo tạm thời, có thể thay bằng ảnh logo chính thức sau.

---

## 1. Kiến trúc chung của hệ thống Slearning

- **Website:** HTML, CSS, JavaScript (repository `slearning-web`)
- **Ứng dụng Android:** Flutter + Dart + Dio (repository này — `slearning-android`)
- **Backend dùng chung:** Flask REST API (nằm trong repository `slearning-web`)
- **Cơ sở dữ liệu dùng chung:** PostgreSQL (nằm trong repository `slearning-web`)

Repository `slearning-android` **chỉ chứa ứng dụng Flutter Android**, không tạo Backend hoặc Database riêng.

---

## 2. Cấu trúc thư mục

```text
slearning-android/
├── apps/
│   └── mobile/                     # Ứng dụng Flutter (Android)
│       ├── android/                # Cấu hình build Android
│       ├── test/                   # Kiểm thử widget cơ bản
│       ├── pubspec.yaml            # Khai báo package (dio, cupertino_icons)
│       └── lib/
│           ├── constants/          # Bảng màu dùng chung (không Gradient)
│           │   └── app_colors.dart
│           ├── data/               # Dữ liệu mẫu phục vụ kiểm thử giao diện
│           │   └── sample_data.dart
│           ├── models/             # Model dữ liệu: User, Course, Lesson
│           ├── services/           # Cấu hình URL Flask API, Dio client, AuthService
│           ├── widgets/            # Widget dùng chung (CourseCard)
│           ├── screens/            # Các màn hình User và Admin
│           └── main.dart           # Cấu hình theme và khởi chạy ứng dụng
├── docs/
│   └── PROJECT_SPEC.md             # Đặc tả phạm vi và kiến trúc dự án
├── .gitignore
└── README.md
```

---

## 3. Cài đặt và chạy Flutter Mobile

1. Di chuyển vào thư mục ứng dụng Flutter:
   ```powershell
   cd apps/mobile
   ```
2. Tải thư viện Dart/Flutter:
   ```powershell
   flutter pub get
   ```
3. Kiểm tra lỗi và quy tắc code:
   ```powershell
   flutter analyze
   ```
4. Chạy kiểm thử widget:
   ```powershell
   flutter test
   ```
5. Chạy ứng dụng trên Android Emulator hoặc điện thoại thật:
   ```powershell
   flutter run
   ```

### Ghi chú cấu hình địa chỉ Flask API (dùng ở giai đoạn nối API)
File cấu hình tập trung tại `apps/mobile/lib/services/api_config.dart`:
- Trên **Android Emulator:** địa chỉ `localhost` của máy tính là `10.0.2.2` (ví dụ `http://10.0.2.2:5000/api`).
- Trên **điện thoại Android thật** cùng Wi-Fi: đổi thành IP LAN của máy tính chạy Flask API (ví dụ `http://192.168.1.10:5000/api`).

> Giai đoạn hiện tại ứng dụng đang dùng **dữ liệu mẫu (`sample_data.dart`)** để hoàn thiện và kiểm tra toàn bộ giao diện. Việc kết nối Flask API thật sẽ thực hiện ở giai đoạn tiếp theo.
