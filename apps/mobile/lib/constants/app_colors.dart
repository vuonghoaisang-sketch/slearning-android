import 'package:flutter/material.dart';

// ===============================================================
// BỘ MÀU ĐỘNG THEO CHẾ ĐỘ SÁNG / TỐI (trả về bởi AppColors.of(context))
// 100% màu đơn Solid Color — TUYỆT ĐỐI KHÔNG dùng Gradient
// ===============================================================
class AppColorPalette {
  final bool isDark;
  final Color primary;
  final Color primaryDark;
  final Color primarySoft;
  final Color background;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color progressTrack;

  const AppColorPalette({
    required this.isDark,
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.background,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.progressTrack,
  });
}

// ===============================================================
// BẢNG MÀU ĐƠN SẮC "TÍM SÁNG" CHUYỂN TỪ FILE HTML PREVIEW
// TUYỆT ĐỐI KHÔNG SỬ DỤNG GRADIENT (chỉ dùng màu đơn Solid Color)
// ===============================================================
class AppColors {
  // ----------------------------
  // 1. MÀU CHẾ ĐỘ SÁNG (Light Mode)
  // ----------------------------
  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryDark = Color(0xFF5B21B6);
  static const Color primarySoft = Color(0xFFF3E8FF);

  static const Color background = Color(0xFFF8F7FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E1F2);

  static const Color textPrimary = Color(0xFF130F26);
  static const Color textSecondary = Color(0xFF4B4663);
  static const Color textMuted = Color(0xFF7B7496);

  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);

  static const Color progressTrack = Color(0xFFE5E1F2);
  static const Color snackBarBg = Color(0xFF323232);

  // ----------------------------
  // 2. MÀU CHẾ ĐỘ TỐI (Dark Mode)
  // ----------------------------
  static const Color darkPrimary = Color(0xFFA78BFA);
  static const Color darkPrimaryDark = Color(0xFF4C1D95);
  static const Color darkPrimarySoft = Color(0xFF2A1F4D);

  static const Color darkBackground = Color(0xFF110E1B);
  static const Color darkSurface = Color(0xFF1C172B);
  static const Color darkBorder = Color(0xFF2E2747);

  static const Color darkTextPrimary = Color(0xFFF8F7FC);
  static const Color darkTextSecondary = Color(0xFFC9C3DE);
  static const Color darkTextMuted = Color(0xFF948CB0);

  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color darkSuccessSoft = Color(0xFF143624);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkWarningSoft = Color(0xFF3B2B12);
  static const Color darkDanger = Color(0xFFF87171);
  static const Color darkDangerSoft = Color(0xFF3F171D);
  static const Color darkProgressTrack = Color(0xFF2E2747);

  // ----------------------------
  // 3. MÀU KHUNG VIDEO BÀI HỌC
  // ----------------------------
  static const Color videoSurface = Color(0xFF0F172A);
  static const Color videoControlBar = Color(0xFF07050E);
  static const Color videoTrack = Color(0xFF334155);

  // Bảng màu hằng cho chế độ Sáng và Tối
  static const AppColorPalette light = AppColorPalette(
    isDark: false,
    primary: primary,
    primaryDark: primaryDark,
    primarySoft: primarySoft,
    background: background,
    surface: surface,
    border: border,
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textMuted: textMuted,
    success: success,
    successSoft: successSoft,
    warning: warning,
    warningSoft: warningSoft,
    danger: danger,
    dangerSoft: dangerSoft,
    progressTrack: progressTrack,
  );

  static const AppColorPalette dark = AppColorPalette(
    isDark: true,
    primary: darkPrimary,
    primaryDark: darkPrimaryDark,
    primarySoft: darkPrimarySoft,
    background: darkBackground,
    surface: darkSurface,
    border: darkBorder,
    textPrimary: darkTextPrimary,
    textSecondary: darkTextSecondary,
    textMuted: darkTextMuted,
    success: darkSuccess,
    successSoft: darkSuccessSoft,
    warning: darkWarning,
    warningSoft: darkWarningSoft,
    danger: darkDanger,
    dangerSoft: darkDangerSoft,
    progressTrack: darkProgressTrack,
  );

  // ===============================================================
  // HÀM LẤY BẢNG MÀU ĐỘNG THEO Theme.of(context)
  // QUAN TRỌNG: Đọc Theme.of(context).brightness để MỌI màn hình trong
  // Navigator stack tự động rebuild NGAY KHI gạt công tắc Sáng / Tối!
  // ===============================================================
  static AppColorPalette of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? dark : light;
  }

  // ----------------------------
  // 4. BỘ 5 MÀU BÌA KHÓA HỌC (xoay vòng theo course.id)
  // ----------------------------
  static const List<CourseCoverTheme> coverThemes = [
    CourseCoverTheme(
      backgroundColor: Color(0xFF7C3AED),
      accentColor: Color(0xFF6D28D9),
      icon: Icons.code,
    ),
    CourseCoverTheme(
      backgroundColor: Color(0xFF5B21B6),
      accentColor: Color(0xFF4C1D95),
      icon: Icons.dns_outlined,
    ),
    CourseCoverTheme(
      backgroundColor: Color(0xFF4338CA),
      accentColor: Color(0xFF3730A3),
      icon: Icons.storage_outlined,
    ),
    CourseCoverTheme(
      backgroundColor: Color(0xFF3730A3),
      accentColor: Color(0xFF312E81),
      icon: Icons.palette_outlined,
    ),
    CourseCoverTheme(
      backgroundColor: Color(0xFF6D28D9),
      accentColor: Color(0xFF5B21B6),
      icon: Icons.menu_book_rounded,
    ),
  ];

  // Lấy màu bìa và icon mặc định theo mã khóa học
  static CourseCoverTheme getCoverTheme(int courseId) {
    final index = (courseId - 1).abs() % coverThemes.length;
    return coverThemes[index];
  }

  // ----------------------------
  // 5. HÀM LẤY MÀU ĐỘNG THEO BIẾN isDark (giữ tương thích cho helper nội bộ)
  // ----------------------------
  static Color primaryOf(bool isDark) => isDark ? darkPrimary : primary;
  static Color primaryDarkOf(bool isDark) =>
      isDark ? darkPrimaryDark : primaryDark;
  static Color primarySoftOf(bool isDark) =>
      isDark ? darkPrimarySoft : primarySoft;
  static Color backgroundOf(bool isDark) =>
      isDark ? darkBackground : background;
  static Color surfaceOf(bool isDark) => isDark ? darkSurface : surface;
  static Color borderOf(bool isDark) => isDark ? darkBorder : border;
  static Color textPrimaryOf(bool isDark) =>
      isDark ? darkTextPrimary : textPrimary;
  static Color textSecondaryOf(bool isDark) =>
      isDark ? darkTextSecondary : textSecondary;
  static Color textMutedOf(bool isDark) => isDark ? darkTextMuted : textMuted;
  static Color successOf(bool isDark) => isDark ? darkSuccess : success;
  static Color successSoftOf(bool isDark) =>
      isDark ? darkSuccessSoft : successSoft;
  static Color warningOf(bool isDark) => isDark ? darkWarning : warning;
  static Color warningSoftOf(bool isDark) =>
      isDark ? darkWarningSoft : warningSoft;
  static Color dangerOf(bool isDark) => isDark ? darkDanger : danger;
  static Color dangerSoftOf(bool isDark) =>
      isDark ? darkDangerSoft : dangerSoft;
  static Color progressTrackOf(bool isDark) =>
      isDark ? darkProgressTrack : progressTrack;
}

// Lớp nhỏ lưu cặp màu nền, màu khung icon và icon đại diện cho ảnh bìa khóa học
class CourseCoverTheme {
  final Color backgroundColor;
  final Color accentColor;
  final IconData icon;

  const CourseCoverTheme({
    required this.backgroundColor,
    required this.accentColor,
    required this.icon,
  });
}
