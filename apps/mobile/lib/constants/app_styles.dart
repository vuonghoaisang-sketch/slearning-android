import 'package:flutter/material.dart';

// ===============================================================
// CÁC HẰNG SỐ KÍCH THƯỚC, BO GÓC, KHOẢNG CÁCH & CÀI ĐẶT ỨNG DỤNG
// Giúp chỉnh nhanh toàn bộ giao diện ở một nơi duy nhất
// ===============================================================
class AppStyles {
  // Chiều cao các thanh và nút chuẩn (khớp file HTML preview)
  static const double headerHeight = 54.0;
  static const double bottomNavHeight = 60.0;
  static const double buttonHeight = 48.0;
  static const double inputHeight = 48.0;

  // Độ bo góc chuẩn
  static const double radiusSmall = 8.0;
  static const double radiusInput = 12.0;
  static const double radiusCard = 12.0;
  static const double radiusCardLarge = 14.0;
  static const double radiusBanner = 16.0;

  // Khoảng cách lề chuẩn
  static const EdgeInsets pagePadding = EdgeInsets.all(16);
  static const EdgeInsets cardPadding = EdgeInsets.all(14);
}

// ===============================================================
// CÀI ĐẶT HIỂN THỊ DÙNG CHUNG (Chế độ Tối, Thông báo, Cỡ chữ, Ngôn ngữ)
// Sử dụng ValueNotifier có sẵn của Flutter (không cần cài package ngoài)
// ===============================================================
class AppSettings {
  // Bộ đếm thay đổi để main.dart lắng nghe và cập nhật lại toàn bộ giao diện
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  // Chế độ tối (false = Sáng, true = Tối)
  static bool isDark = false;

  // Bật/tắt hiển thị SnackBar thông báo khi thao tác
  static bool notificationsEnabled = true;

  // Ngôn ngữ hiện tại: 'vi' (Tiếng Việt) hoặc 'en' (English)
  static String language = 'vi';

  // Cỡ chữ hiện tại: 'small' (0.9), 'normal' (1.0), 'large' (1.12)
  static String fontSize = 'normal';

  // Lấy hệ số phóng to/thu nhỏ chữ
  static double get fontScale {
    if (fontSize == 'small') return 0.9;
    if (fontSize == 'large') return 1.12;
    return 1.0;
  }

  // Lấy nhãn cỡ chữ hiển thị theo ngôn ngữ
  static String get fontSizeLabel {
    if (fontSize == 'small') return tr('Nhỏ', 'Small');
    if (fontSize == 'large') return tr('Lớn', 'Large');
    return tr('Vừa', 'Normal');
  }

  // Hàm dịch nhanh Việt / Anh (khớp hàm t(vi, en) trong bản HTML)
  static String tr(String vi, String en) {
    return language == 'en' ? en : vi;
  }

  // Đổi chế độ Sáng / Tối
  static void setDarkMode(bool value) {
    isDark = value;
    version.value++;
  }

  // Đổi trạng thái bật / tắt thông báo
  static void setNotifications(bool value) {
    notificationsEnabled = value;
    version.value++;
  }

  // Đổi cỡ chữ ('small' | 'normal' | 'large')
  static void setFontSize(String size) {
    fontSize = size;
    version.value++;
  }

  // Đổi ngôn ngữ ('vi' | 'en')
  static void setLanguage(String lang) {
    language = lang;
    version.value++;
  }
}

// Hàm tiện ích hiện SnackBar kiểu Android cơ bản (tôn trọng công tắc Thông báo)
void showAppSnackBar(
  BuildContext context,
  String message, {
  Color? backgroundColor,
}) {
  if (!AppSettings.notificationsEnabled) {
    return;
  }
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      // Nội dung thông báo
      content: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      // Màu nền xám tối chuẩn Android (hoặc màu truyền vào)
      backgroundColor: backgroundColor ?? const Color(0xFF323232),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      duration: const Duration(milliseconds: 2400),
    ),
  );
}
