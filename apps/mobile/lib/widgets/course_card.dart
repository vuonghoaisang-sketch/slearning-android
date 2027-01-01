import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../data/sample_data.dart';
import '../models/course_model.dart';

// ===============================================================
// WIDGET DÙNG CHUNG: THẺ KHÓA HỌC (CourseCard)
// - Ảnh bìa tỷ lệ 16:10 + BoxFit.cover + vuông góc (BorderRadius.zero)
// - Chiều cao ảnh nhận trực tiếp từ GridView qua `imageHeight` để ôm sát nội dung
// - Tự động đổi màu Sáng / Tối qua Theme.of(context) & AppColors.of(context)
// - TUYỆT ĐỐI KHÔNG dùng Gradient
// ===============================================================
class CourseCard extends StatelessWidget {
  // Dữ liệu khóa học
  final CourseModel course;

  // Số bài học thuộc khóa (null nếu API danh sách chưa trả số lượng bài)
  final int? lessonCount;

  // Trạng thái đã đăng ký / đang trong giỏ hàng
  final bool isEnrolled;
  final bool isInCart;

  // Tag / chủ đề đang lọc để tô nổi màu tím
  final String activeTag;

  // Chế độ màn hình rộng (giữ lại để tương thích nơi gọi cũ)
  final bool isWide;

  // Sự kiện chạm
  final VoidCallback onTap;
  final void Function(String tagId)? onTagTap;
  final VoidCallback? onCartTap;

  // --- CÁC THUỘC TÍNH TÙY CHỈNH GIAO DIỆN TRỰC TIẾP ---
  final double? imageHeight; // Chiều cao ảnh bìa cố định (tính từ LayoutBuilder)
  final double imageAspectRatio; // Tỷ lệ dự phòng khi không truyền imageHeight (16/10)
  final double borderRadius; // Độ bo góc Card ngoài (0 = góc vuông đồng nhất ảnh)
  final double borderWidth; // Độ dày viền Card (1px)
  final EdgeInsets contentPadding; // Khoảng cách bên trong phần nội dung

  const CourseCard({
    super.key,
    required this.course,
    this.lessonCount,
    this.isEnrolled = false,
    this.isInCart = false,
    this.activeTag = 'all',
    this.isWide = false,
    required this.onTap,
    this.onTagTap,
    this.onCartTap,
    this.imageHeight,
    this.imageAspectRatio = 16 / 10,
    this.borderRadius = 0,
    this.borderWidth = 1,
    this.contentPadding = const EdgeInsets.all(12),
  });

  // ===============================================================
  // ẢNH BÌA KHÓA HỌC: Tỷ lệ 16:10 + BoxFit.cover + KHÔNG BO GÓC
  // ===============================================================
  Widget _buildCover(AppColorPalette colors) {
    final theme = AppColors.getCoverTheme(course.id);
    final url = course.thumbnailUrl;

    // Nội dung ảnh xếp chồng nhãn "Đã học"
    final coverContent = Stack(
      fit: StackFit.expand,
      children: [
        // Khung ảnh vuông góc (không dùng BorderRadius)
        Container(
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.center,
          // Màu nền đơn sắc khi chưa có URL ảnh hoặc tải ảnh lỗi
          color: theme.backgroundColor,
          child: (url != null && url.isNotEmpty)
              ? Image.network(
                  url,
                  width: double.infinity,
                  height: double.infinity,
                  // BoxFit.cover giúp ảnh lấp đầy khung mà không méo / kéo giãn
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildCoverIconBox(theme);
                  },
                )
              : _buildCoverIconBox(theme),
        ),

        // Badge "Đã học" đặt gọn góc trên trái (cỡ chữ 12)
        if (isEnrolled)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.successSoft,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                AppSettings.tr('Đã học', 'Enrolled'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.success,
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
    );

    // Nếu GridView truyền imageHeight -> dùng chiều cao cố định khớp 16:10
    if (imageHeight != null) {
      return SizedBox(
        width: double.infinity,
        height: imageHeight,
        child: coverContent,
      );
    }

    return AspectRatio(
      aspectRatio: imageAspectRatio,
      child: coverContent,
    );
  }

  // Ô icon vuông chính giữa ảnh bìa (khi chưa có hình ảnh URL)
  Widget _buildCoverIconBox(CourseCoverTheme theme) {
    return Container(
      // Kích thước khung icon dự phòng
      width: 50,
      height: 50,
      alignment: Alignment.center,
      // Nền màu đơn đậm hơn nền bìa, góc vuông đồng nhất
      color: theme.accentColor,
      child: Icon(
        theme.icon,
        size: 28,
        color: Colors.white,
      ),
    );
  }

  // Icon trạng thái bên phải hàng chân thẻ (KHÔNG có khung bao quanh)
  Widget _buildCartIcon(AppColorPalette colors) {
    if (isEnrolled) {
      // Icon tick xanh khi đã đăng ký học
      return Icon(
        Icons.check_circle,
        size: 24,
        color: colors.success,
      );
    }

    if (isInCart) {
      // Icon giỏ hàng có dấu tick khi khóa học đã trong giỏ
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.shopping_cart,
            size: 24,
            color: colors.primary,
          ),
          Positioned(
            top: -3,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 12,
                color: colors.success,
              ),
            ),
          ),
        ],
      );
    }

    // Icon giỏ hàng trần màu tím khi chưa mua
    return Icon(
      Icons.add_shopping_cart_outlined,
      size: 24,
      color: colors.primary,
    );
  }

  // Chip tag danh mục (không dấu #, cỡ chữ 12, padding ngang 10 dọc 4, bo góc 6)
  Widget _buildCategoryTag({
    required String label,
    required bool isActive,
    required AppColorPalette colors,
    VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? colors.primary : colors.primarySoft,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : colors.primary,
            height: 1.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Lấy màu động theo Theme.of(context) để đồng bộ Sáng / Tối tức thì
    final colorScheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);

    final priceColor = course.price <= 0 ? colors.success : colors.primary;
    final priceText = course.price <= 0
        ? AppSettings.tr('Miễn phí', 'Free')
        : course.formattedPrice;

    final effectiveTopic = (course.topic ?? '').trim();
    final effectiveLessonCount = lessonCount ?? course.totalLessons;

    // ===============================================================
    // KHUNG CARD NGOÀI (màu nền surface theo theme, viền mảnh 1px)
    // ===============================================================
    return Container(
      width: double.infinity,
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        // Màu nền thẻ theo Theme hiện tại
        color: colorScheme.surface,
        // Độ bo góc thẻ (mặc định 0 -> vuông vức đồng nhất ảnh bìa)
        borderRadius: BorderRadius.circular(borderRadius),
        // Đường viền mảnh 1px theo theme
        border: Border.all(
          color: colors.border,
          width: borderWidth,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Ảnh bìa phía trên (16:10, BoxFit.cover, vuông góc)
              _buildCover(colors),

              // 2. Phần nội dung bên dưới (padding đều 12px)
              Expanded(
                child: Padding(
                  padding: contentPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // (1) Tag danh mục (không dấu #)
                      if (effectiveTopic.isNotEmpty) ...[
                        _buildCategoryTag(
                          label: effectiveTopic,
                          isActive: activeTag.toLowerCase() ==
                              effectiveTopic.toLowerCase(),
                          colors: colors,
                          onPressed: onTagTap == null
                              ? null
                              : () => onTagTap!(effectiveTopic),
                        ),
                        const SizedBox(height: 8),
                      ] else if (course.tags.isNotEmpty) ...[
                        _buildCategoryTag(
                          label: SampleData.getTagLabel(course.tags.first),
                          isActive: activeTag == course.tags.first,
                          colors: colors,
                          onPressed: onTagTap == null
                              ? null
                              : () => onTagTap!(course.tags.first),
                        ),
                        const SizedBox(height: 8),
                      ],

                      // (2) Tên khóa học (cỡ chữ 16, đậm, tối đa 2 dòng)
                      Text(
                        course.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                          height: 1.25,
                        ),
                        textAlign: TextAlign.left,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),

                      // (3) Mô tả ngắn (cỡ chữ 13.5, tối đa 2 dòng)
                      Text(
                        course.description,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                          height: 1.35,
                        ),
                        textAlign: TextAlign.left,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // (4) Hàng số bài học (icon sách 16px + chữ 13.5px)
                      if (effectiveLessonCount != null)
                        Row(
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              size: 16,
                              color: colors.textMuted,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                '$effectiveLessonCount ${AppSettings.tr('bài học', 'lessons')}',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: colors.textMuted,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                      // (5) Khoảng co giãn tối thiểu & đường kẻ ngang tách khu vực giá
                      const Spacer(),
                      Divider(
                        height: 14,
                        thickness: 1,
                        color: colors.border,
                      ),

                      // (6) Hàng chân thẻ: Giá bên trái | Icon trần bên phải
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              priceText,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: priceColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (onCartTap != null) ...[
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: onCartTap,
                              borderRadius: BorderRadius.circular(6),
                              child: _buildCartIcon(colors),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
