import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/course_model.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import 'login_screen.dart';
import 'main_nav_screen.dart';

// ===============================================================
// MÀN HÌNH THANH TOÁN GIẢ LẬP (CheckoutScreen)
// - Nhận danh sách khóa học đã chọn từ CartScreen (không dùng SampleData)
// - Cho phép xác nhận đăng ký trực tiếp khi tổng tiền bằng 0đ (không cần chọn phương thức)
// - Tổng tiền > 0: chọn MoMo, Chuyển khoản ngân hàng hoặc Thẻ ngân hàng
// - Không thu thập số thẻ, OTP, mật khẩu ngân hàng hay giao dịch tiền thật
// - Giả lập xử lý thành công -> gọi POST /api/cart/checkout -> Khóa học của tôi
// - Nếu API thất bại -> giữ nguyên giỏ hàng và đơn hàng để người dùng thử lại
// ===============================================================
class CheckoutScreen extends StatefulWidget {
  final List<CourseModel> courses;
  final Duration simulationDelay;

  const CheckoutScreen({
    super.key,
    this.courses = const [],
    this.simulationDelay = const Duration(milliseconds: 600),
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String? _selectedMethod;
  bool _isProcessing = false;

  double get _totalPrice =>
      widget.courses.fold<double>(0, (sum, course) => sum + course.price);

  bool get _isFreeOrder => _totalPrice <= 0;

  bool get _hasValidPaymentMethod {
    if (widget.courses.isEmpty) return false;
    // Khóa học miễn phí (tổng tiền = 0đ): không cần chọn phương thức thanh toán
    if (_isFreeOrder) return true;
    return _selectedMethod == 'momo' ||
        _selectedMethod == 'bank' ||
        _selectedMethod == 'card';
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

  Future<void> _handlePayNow() async {
    if (!_hasValidPaymentMethod || _isProcessing) {
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // 1. Giả lập bước xác nhận thanh toán thành công (không thu tiền thật)
      await Future<void>.delayed(widget.simulationDelay);
      if (!mounted) return;

      // 2. Chỉ gọi API checkout sau khi bước giả lập thanh toán thành công
      final enrolledIds = await CartService.instance.checkout(
        courseIds: widget.courses.map((c) => c.id).toList(),
      );
      if (!mounted) return;

      // 3. Thành công -> chuyển sang tab Khóa học của tôi
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const MainNavScreen(initialIndex: 1),
        ),
        (route) => false,
      );
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Thanh toán thành công! Đã đăng ký ${enrolledIds.length} khóa học.',
          'Payment successful! Enrolled in ${enrolledIds.length} course(s).',
        ),
        backgroundColor: AppColors.of(context).success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      // API thất bại -> giữ nguyên giỏ hàng và đơn hàng, báo lỗi rõ ràng
      setState(() => _isProcessing = false);
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Thanh toán chưa hoàn tất. Giỏ hàng của bạn vẫn được giữ nguyên.',
          'Checkout failed. Your cart has been preserved.',
        ),
        backgroundColor: AppColors.of(context).danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final selectedItems = widget.courses;
    final total = _totalPrice;

    final methods = [
      (
        'momo',
        'MoMo',
        AppSettings.tr(
          'Thanh toán mô phỏng qua ví điện tử MoMo',
          'Simulated MoMo e-wallet payment',
        ),
        Icons.account_balance_wallet_outlined,
      ),
      (
        'bank',
        AppSettings.tr('Chuyển khoản ngân hàng', 'Bank transfer'),
        AppSettings.tr(
          'Thanh toán mô phỏng chuyển khoản ngân hàng 24/7',
          'Simulated 24/7 bank transfer',
        ),
        Icons.account_balance_outlined,
      ),
      (
        'card',
        AppSettings.tr('Thẻ ngân hàng', 'Bank card'),
        AppSettings.tr(
          'Thanh toán mô phỏng qua thẻ ngân hàng (không cần nhập số thẻ)',
          'Simulated bank card payment (no card info collected)',
        ),
        Icons.credit_card_outlined,
      ),
    ];
    final totalDisplay = _isFreeOrder ? '0đ' : _formatPrice(total);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppSettings.tr('Thanh toán', 'Checkout')),
      ),
      body: selectedItems.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppSettings.tr(
                        'Chưa có khóa học nào trong đơn hàng',
                        'No courses in this order',
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryOf(isDark),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        AppSettings.tr('Quay lại giỏ hàng', 'Back to cart'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Danh sách khóa học trong đơn hàng
                      _buildLabel(
                        '${AppSettings.tr('ĐƠN HÀNG CỦA BẠN', 'YOUR ORDER')} (${selectedItems.length})',
                        isDark,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(isDark),
                          border: Border.all(
                            color: AppColors.borderOf(isDark),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            for (int i = 0; i < selectedItems.length; i++) ...[
                              if (i > 0)
                                Divider(
                                  height: 1,
                                  color: AppColors.borderOf(isDark),
                                ),
                              _buildOrderItem(selectedItems[i], isDark),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 2. Phương thức thanh toán (dùng chung giao diện cho cả khóa miễn phí và có phí)
                      _buildLabel(
                        AppSettings.tr(
                          'PHƯƠNG THỨC THANH TOÁN',
                          'PAYMENT METHOD',
                        ),
                        isDark,
                      ),
                      for (final method in methods) ...[
                        _buildMethodCard(
                          id: method.$1,
                          title: method.$2,
                          subtitle: method.$3,
                          icon: method.$4,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (!_isFreeOrder && !_hasValidPaymentMethod)
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 8),
                          child: Text(
                            AppSettings.tr(
                              'Vui lòng chọn một phương thức thanh toán để tiếp tục.',
                              'Please select a payment method to continue.',
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMutedOf(isDark),
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),

                      // 3. Tổng kết đơn hàng
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(isDark),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.borderOf(isDark),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppSettings.tr(
                                    'Số lượng khóa học',
                                    'Courses count',
                                  ),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.textSecondaryOf(isDark),
                                  ),
                                ),
                                Text(
                                  '${selectedItems.length}',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimaryOf(isDark),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Divider(
                              height: 1,
                              color: AppColors.borderOf(isDark),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    AppSettings.tr('Tổng tiền', 'Total'),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimaryOf(isDark),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    totalDisplay,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: total <= 0
                                          ? AppColors.successOf(isDark)
                                          : AppColors.primaryOf(isDark),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

      // FOOTER: Nút Thanh toán ngay (chỉ bật khi đã chọn phương thức phù hợp)
      bottomNavigationBar: selectedItems.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(14),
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
                child: SizedBox(
                  height: AppStyles.buttonHeight,
                  child: ElevatedButton(
                    onPressed: (_hasValidPaymentMethod && !_isProcessing)
                        ? _handlePayNow
                        : null,
                    child: _isProcessing
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                AppSettings.tr(
                                  'Đang xử lý thanh toán...',
                                  'Processing payment...',
                                ),
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            '${AppSettings.tr('Thanh toán ngay', 'Pay now')} • $totalDisplay',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildOrderItem(CourseModel course, bool isDark) {
    final theme = AppColors.getCoverTheme(course.id);
    final url = course.thumbnailUrl;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ảnh bìa 16:10 vuông góc, BoxFit.cover
          SizedBox(
            width: 100,
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Container(
                alignment: Alignment.center,
                color: theme.backgroundColor,
                child: (url != null && url.isNotEmpty)
                    ? Image.network(
                        url,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            theme.icon,
                            size: 22,
                            color: Colors.white,
                          );
                        },
                      )
                    : Icon(theme.icon, size: 22, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryOf(isDark),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _formatPrice(course.price),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: course.price <= 0
                            ? AppColors.successOf(isDark)
                            : AppColors.primaryOf(isDark),
                      ),
                    ),
                    if (course.totalLessons != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 13.5,
                            color: AppColors.textMutedOf(isDark),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${course.totalLessons} ${AppSettings.tr('bài học', 'lessons')}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMutedOf(isDark),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: AppColors.textMutedOf(isDark),
        ),
      ),
    );
  }

  Widget _buildMethodCard({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = _selectedMethod == id;
    return InkWell(
      onTap: _isProcessing
          ? null
          : () => setState(() => _selectedMethod = id),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primarySoftOf(isDark)
              : AppColors.surfaceOf(isDark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryOf(isDark)
                : AppColors.borderOf(isDark),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryOf(isDark)
                    : AppColors.primarySoftOf(isDark),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isSelected
                    ? Colors.white
                    : AppColors.primaryOf(isDark),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOf(isDark),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            AppSettings.tr('Đang chọn', 'Selected'),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondaryOf(isDark),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected
                  ? AppColors.primaryOf(isDark)
                  : AppColors.borderOf(isDark),
            ),
          ],
        ),
      ),
    );
  }
}
