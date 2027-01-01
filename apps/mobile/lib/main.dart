import 'package:flutter/material.dart';
import 'constants/app_colors.dart';
import 'constants/app_styles.dart';
import 'screens/login_screen.dart';

// Ẩn thanh cuộn (scrollbar) xám mặc định trên toàn ứng dụng (vẫn cuộn mượt bình thường)
class _NoScrollbarBehavior extends MaterialScrollBehavior {
  const _NoScrollbarBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

void main() {
  runApp(const SlearningApp());
}

// ===============================================================
// WIDGET GỐC CỦA ỨNG DỤNG SLEARNING
// Lắng nghe AppSettings.version bằng ListenableBuilder để cập nhật
// tức thì Chế độ Sáng/Tối, Cỡ chữ và Ngôn ngữ trên toàn bộ ứng dụng.
// Khai báo ĐẦY ĐỦ cả theme (Sáng) và darkTheme (Tối) với 100% màu đơn.
// ===============================================================
class SlearningApp extends StatelessWidget {
  const SlearningApp({super.key});

  // Hàm tạo ThemeData màu đơn cho chế độ Sáng (isDark = false) hoặc Tối (isDark = true)
  ThemeData _buildTheme(bool isDark) {
    final colors = isDark ? AppColors.dark : AppColors.light;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,

      // Bảng màu tường minh 100% Solid Color (không sinh màu loang / Gradient)
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: colors.primary,
        onPrimary: Colors.white,
        secondary: colors.primaryDark,
        onSecondary: Colors.white,
        error: colors.danger,
        onError: Colors.white,
        surface: colors.surface,
        onSurface: colors.textPrimary,
      ),

      // Màu nền mặc định của tất cả Scaffold
      scaffoldBackgroundColor: colors.background,

      // Cấu hình AppBar (bao gồm cả iconTheme và actionsIconTheme cho icon bánh răng / quay lại)
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        iconTheme: IconThemeData(color: colors.textPrimary, size: 22),
        actionsIconTheme: IconThemeData(color: colors.textPrimary, size: 22),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 17.5,
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
        ),
        shape: Border(
          bottom: BorderSide(color: colors.border, width: 1),
        ),
      ),

      // Cấu hình Card phẳng, viền mảnh 1px
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusCardLarge),
          side: BorderSide(color: colors.border, width: 1),
        ),
      ),

      // Cấu hình BottomNavigationBar đồng bộ Sáng / Tối
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      // Cấu hình Dialog / Modal
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.border, width: 1),
        ),
      ),

      // Cấu hình nút chính ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusInput),
          ),
        ),
      ),

      // Cấu hình nút viền OutlinedButton
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary, width: 1),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusInput),
          ),
        ),
      ),

      // Cấu hình ô nhập liệu TextField
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(color: colors.textMuted, fontSize: 13.5),
        labelStyle: TextStyle(color: colors.textSecondary, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusInput),
          borderSide: BorderSide(color: colors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusInput),
          borderSide: BorderSide(color: colors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusInput),
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusInput),
          borderSide: BorderSide(color: colors.danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radiusInput),
          borderSide: BorderSide(color: colors.danger, width: 1.5),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primary;
          }
          return colors.border;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.version,
      builder: (context, _) {
        final isDark = AppSettings.isDark;
        final textScale = AppSettings.fontScale;

        return MaterialApp(
          title: 'Slearning',
          debugShowCheckedModeBanner: false,
          // Ẩn thanh cuộn xám trên tất cả các trang (đặc biệt khi chạy Chrome)
          scrollBehavior: const _NoScrollbarBehavior(),
          // Khai báo đầy đủ cả theme (Sáng) và darkTheme (Tối)
          theme: _buildTheme(false),
          darkTheme: _buildTheme(true),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          // Áp dụng hệ số cỡ chữ do người dùng chọn trong Cài đặt
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const LoginScreen(),
        );
      },
    );
  }
}
