import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

// ===============================================================
// LOGO STUDY-S (Mũ tốt nghiệp + Chữ S + Trang sách mở)
// Chuyển trực tiếp từ SVG trong file HTML preview (100% màu đơn)
// ===============================================================
class StudySLogo extends StatelessWidget {
  // Kích thước chiều rộng và chiều cao logo (hình vuông)
  final double size;

  // Cho phép ghi đè màu chính / màu đậm nếu muốn
  final Color? primaryColor;
  final Color? darkColor;

  const StudySLogo({
    super.key,
    this.size = 48,
    this.primaryColor,
    this.darkColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final mainColor = primaryColor ?? AppColors.primaryOf(isDark);
    final accentColor = darkColor ?? AppColors.primaryDarkOf(isDark);

    // SizedBox cố định kích thước vùng vẽ logo
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StudySLogoPainter(
          primaryColor: mainColor,
          darkColor: accentColor,
        ),
      ),
    );
  }
}

// Bộ vẽ vector dựa trên tọa độ viewBox="0 0 64 64" của file HTML
class _StudySLogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color darkColor;

  _StudySLogoPainter({
    required this.primaryColor,
    required this.darkColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 64.0;
    final scaleY = size.height / 64.0;
    canvas.scale(scaleX, scaleY);

    final paintPrimary = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final paintDark = Paint()
      ..color = darkColor
      ..style = PaintingStyle.fill;

    // 1. Mũ tốt nghiệp (Mortarboard)
    final hatTop = Path()
      ..moveTo(32, 4)
      ..lineTo(54, 13)
      ..lineTo(32, 22)
      ..lineTo(10, 13)
      ..close();
    canvas.drawPath(hatTop, paintPrimary);

    final hatBase = Path()
      ..moveTo(20, 17)
      ..lineTo(20, 22.5)
      ..cubicTo(20, 24.6, 25.4, 26.2, 32, 26.2)
      ..cubicTo(38.6, 26.2, 44, 24.6, 44, 22.5)
      ..lineTo(44, 17)
      ..lineTo(32, 22)
      ..close();
    canvas.drawPath(hatBase, paintDark);

    // Dây tua rua bên phải mũ
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(50.5, 13, 2.6, 11),
        const Radius.circular(1.3),
      ),
      paintPrimary,
    );
    canvas.drawCircle(const Offset(51.8, 25.2), 2.5, paintDark);

    // 2. Chữ S cách điệu đậm nét ở giữa
    final letterS = Path()
      ..moveTo(41.5, 31.2)
      ..cubicTo(40, 29, 36.8, 27.6, 32.3, 27.6)
      ..cubicTo(26.2, 27.6, 22.3, 30.4, 22.3, 34.3)
      ..cubicTo(22.3, 38.4, 26.2, 39.9, 32.4, 41)
      ..cubicTo(36.6, 41.7, 38, 42.6, 38, 44.5)
      ..cubicTo(38, 46.5, 35.8, 47.8, 32, 47.8)
      ..cubicTo(28.4, 47.8, 25.7, 46.6, 24.1, 44.5)
      ..lineTo(20, 48)
      ..cubicTo(22.5, 51.2, 26.8, 52.8, 32.2, 52.8)
      ..cubicTo(39, 52.8, 43.8, 49.7, 43.8, 44.3)
      ..cubicTo(43.8, 39.8, 40.2, 37.8, 33.6, 36.6)
      ..cubicTo(29.6, 35.9, 28.2, 35.2, 28.2, 33.7)
      ..cubicTo(28.2, 32.1, 29.8, 31.1, 32.4, 31.1)
      ..cubicTo(35.2, 31.1, 37.2, 32, 38.4, 33.6)
      ..lineTo(41.5, 31.2)
      ..close();
    canvas.drawPath(letterS, paintPrimary);

    // 3. Trang sách mở ở đáy biểu trưng cho học tập
    final leftPage = Path()
      ..moveTo(14, 55.2)
      ..cubicTo(20.2, 53.5, 26.2, 54.4, 30.8, 57)
      ..lineTo(30.8, 60.2)
      ..cubicTo(26.2, 57.8, 20.2, 56.8, 14, 58.4)
      ..close();
    canvas.drawPath(leftPage, paintDark);

    final rightPage = Path()
      ..moveTo(50, 55.2)
      ..cubicTo(43.8, 53.5, 37.8, 54.4, 33.2, 57)
      ..lineTo(33.2, 60.2)
      ..cubicTo(37.8, 57.8, 43.8, 56.8, 50, 58.4)
      ..close();
    canvas.drawPath(rightPage, paintPrimary);
  }

  @override
  bool shouldRepaint(covariant _StudySLogoPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.darkColor != darkColor;
  }
}
