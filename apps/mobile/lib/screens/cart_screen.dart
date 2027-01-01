import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/course_model.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import 'checkout_screen.dart';
import 'course_detail_screen.dart';
import 'login_screen.dart';

// ===============================================================
// MÀN HÌNH GIỎ HÀNG (CartScreen) — KẾT NỐI API THẬT (/api/cart)
// - Ban đầu trống hoàn toàn (không còn dữ liệu giả trong SampleData)
// - Hiển thị đúng tên, ảnh (16:10 BoxFit.cover), giá và tổng tiền
// - Xóa từng khóa qua DELETE /api/cart/<course_id>
// - Nút đáy "Tiến hành thanh toán" -> mở trang CheckoutScreen riêng
// ===============================================================
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<CourseModel> _items = [];
  final Set<int> _selectedIds = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await CartService.instance.getCart();
      if (!mounted) return;
      setState(() {
        _items = items;
        _selectedIds
          ..clear()
          ..addAll(items.map((c) => c.id));
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      setState(() {
        _items = [];
        _selectedIds.clear();
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _items = [];
        _selectedIds.clear();
        _errorMessage = AppSettings.tr(
          'Không thể tải giỏ hàng.',
          'Failed to load cart.',
        );
        _isLoading = false;
      });
    }
  }

  void _redirectToLogin() {
    AuthService.instance.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
    showAppSnackBar(
      context,
      AppSettings.tr(
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        'Session expired. Please sign in again.',
      ),
      backgroundColor: AppColors.of(context).danger,
    );
  }

  String _formatPrice(double price) {
    if (price <= 0) return AppSettings.tr('Miễn phí', 'Free');
    final intPrice = price.round().toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = intPrice.length - 1; i >= 0; i--) {
      buffer.write(intPrice[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write('.');
    }
    return '${buffer.toString().split('').reversed.join()} đ';
  }

  List<CourseModel> get _selectedCourses =>
      _items.where((c) => _selectedIds.contains(c.id)).toList();

  double get _selectedTotal =>
      _selectedCourses.fold(0, (sum, c) => sum + c.price);

  void _toggleSelection(int courseId) {
    setState(() {
      if (_selectedIds.contains(courseId)) {
        _selectedIds.remove(courseId);
      } else {
        _selectedIds.add(courseId);
      }
    });
  }

  void _toggleSelectAll() {
    setState(() {
      final allSelected =
          _items.isNotEmpty && _selectedIds.length == _items.length;
      _selectedIds.clear();
      if (!allSelected) {
        _selectedIds.addAll(_items.map((c) => c.id));
      }
    });
  }

  Future<void> _removeItem(CourseModel course) async {
    try {
      await CartService.instance.removeFromCart(course.id);
      if (!mounted) return;
      setState(() {
        _items.removeWhere((c) => c.id == course.id);
        _selectedIds.remove(course.id);
      });
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Đã xóa khóa học khỏi giỏ hàng',
          'Removed course from cart',
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    }
  }

  Future<void> _openCourseDetail(CourseModel course) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseDetailScreen(course: course),
      ),
    );
    if (!mounted) return;
    await _loadCart();
  }

  Future<void> _proceedToCheckout() async {
    final selected = _selectedCourses;
    if (selected.isEmpty) {
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(courses: selected),
      ),
    );
    if (!mounted) return;
    await _loadCart();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final items = _items;
    final selectedItems = _selectedCourses;
    final total = _selectedTotal;
    final allSelected =
        items.isNotEmpty && selectedItems.length == items.length;

    return Scaffold(
      // HEADER
      appBar: AppBar(
        title: Text('${AppSettings.tr('Giỏ hàng', 'Cart')} (${items.length})'),
      ),

      // BODY
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryOf(isDark),
              ),
            )
          : (_errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          size: 48,
                          color: AppColors.dangerOf(isDark),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadCart,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: Text(AppSettings.tr('Thử lại', 'Retry')),
                        ),
                      ],
                    ),
                  ),
                )
              : (items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.primarySoftOf(isDark),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.shopping_cart_outlined,
                                size: 32,
                                color: AppColors.primaryOf(isDark),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              AppSettings.tr(
                                'Giỏ hàng đang trống',
                                'Your cart is empty',
                              ),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimaryOf(isDark),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppSettings.tr(
                                'Hãy chọn thêm khóa học yêu thích để đăng ký học.',
                                'Browse courses and add your favorites to enroll.',
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondaryOf(isDark),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 46,
                              child: ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  AppSettings.tr(
                                    'Khám phá khóa học',
                                    'Explore courses',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        // Thanh Chọn tất cả
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceOf(isDark),
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.borderOf(isDark),
                                width: 1,
                              ),
                            ),
                          ),
                          child: InkWell(
                            onTap: _toggleSelectAll,
                            child: Row(
                              children: [
                                _buildSolidCheckbox(allSelected, isDark),
                                const SizedBox(width: 10),
                                Text(
                                  '${AppSettings.tr('Chọn tất cả', 'Select all')} (${selectedItems.length}/${items.length})',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimaryOf(isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Danh sách phẳng ngăn cách bởi viền mảnh (Responsive maxWidth 900)
                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 900),
                              child: Container(
                                color: AppColors.surfaceOf(isDark),
                                child: ListView.separated(
                                  itemCount: items.length,
                                  separatorBuilder: (context, index) => Divider(
                                    height: 1,
                                    color: AppColors.borderOf(isDark),
                                  ),
                                  itemBuilder: (context, index) {
                                    final course = items[index];
                                    final theme =
                                        AppColors.getCoverTheme(course.id);
                                    final isChecked =
                                        _selectedIds.contains(course.id);
                                    final priceColor = course.price <= 0
                                        ? AppColors.successOf(isDark)
                                        : AppColors.primaryOf(isDark);

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      child: Row(
                                        children: [
                                          InkWell(
                                            onTap: () =>
                                                _toggleSelection(course.id),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: _buildSolidCheckbox(
                                              isChecked,
                                              isDark,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          // Ảnh bìa tỷ lệ 16:10 VUÔNG GÓC (không BorderRadius)
                                          InkWell(
                                            onTap: () =>
                                                _openCourseDetail(course),
                                            child: SizedBox(
                                              width: 124,
                                              child: AspectRatio(
                                                aspectRatio: 16 / 10,
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  color: theme.backgroundColor,
                                                  child: (course.thumbnailUrl !=
                                                              null &&
                                                          course.thumbnailUrl!
                                                              .isNotEmpty)
                                                      ? Image.network(
                                                          course.thumbnailUrl!,
                                                          width:
                                                              double.infinity,
                                                          height:
                                                              double.infinity,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (
                                                            context,
                                                            error,
                                                            stackTrace,
                                                          ) {
                                                            return Container(
                                                              width: 34,
                                                              height: 34,
                                                              alignment:
                                                                  Alignment
                                                                      .center,
                                                              color: theme
                                                                  .accentColor,
                                                              child: Icon(
                                                                theme.icon,
                                                                size: 18,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            );
                                                          },
                                                        )
                                                      : Container(
                                                          width: 34,
                                                          height: 34,
                                                          alignment:
                                                              Alignment.center,
                                                          color:
                                                              theme.accentColor,
                                                          child: Icon(
                                                            theme.icon,
                                                            size: 18,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          // Thông tin khóa học
                                          Expanded(
                                            child: InkWell(
                                              onTap: () =>
                                                  _openCourseDetail(course),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    course.title,
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors
                                                          .textPrimaryOf(
                                                              isDark),
                                                      height: 1.3,
                                                    ),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    _formatPrice(course.price),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: priceColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          // Nút xóa căn giữa mép phải
                                          IconButton(
                                            tooltip: AppSettings.tr(
                                              'Xóa',
                                              'Remove',
                                            ),
                                            onPressed: () =>
                                                _removeItem(course),
                                            icon: Icon(
                                              Icons.delete_outline,
                                              size: 20,
                                              color: AppColors.dangerOf(isDark),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ))),

      // FOOTER: Tổng tiền + nút Xác nhận đăng ký
      bottomNavigationBar: (_isLoading || _errorMessage != null || items.isEmpty)
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(isDark),
                border: Border(
                  top: BorderSide(
                    color: AppColors.borderOf(isDark),
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppSettings.tr('Tổng tiền', 'Total')} (${selectedItems.length})',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMutedOf(isDark),
                            ),
                          ),
                          Text(
                            _formatPrice(total),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryOf(isDark),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed:
                            selectedItems.isEmpty ? null : _proceedToCheckout,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          '${AppSettings.tr('Tiến hành thanh toán', 'Proceed to checkout')} (${selectedItems.length})',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSolidCheckbox(bool checked, bool isDark) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: checked
            ? AppColors.primaryOf(isDark)
            : AppColors.surfaceOf(isDark),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: checked
              ? AppColors.primaryOf(isDark)
              : AppColors.borderOf(isDark),
          width: 1.5,
        ),
      ),
      child: checked
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
    );
  }
}
