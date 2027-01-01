import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../widgets/study_s_logo.dart';
import 'admin_dashboard_screen.dart';
import 'forgot_password_screen.dart';
import 'main_nav_screen.dart';
import 'register_screen.dart';

// ===============================================================
// MÀN HÌNH ĐĂNG NHẬP (LoginScreen) — MÀN HÌNH KHỞI ĐẦU CỦA ỨNG DỤNG
// Đã bỏ hoàn toàn chức năng Dùng thử và card tài khoản mẫu.
// Tự động căn giữa và phóng to cân đối khi chạy trên Chrome / màn hình rộng.
// ===============================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _isLoading = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.') && !email.contains(' ');
  }

  // Kiểm tra dữ liệu nhập và gọi Flask API đăng nhập thật (POST /api/auth/login)
  Future<void> _handleLogin() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    String? emailErr;
    String? passwordErr;

    if (email.isEmpty) {
      emailErr = AppSettings.tr('Vui lòng nhập email', 'Please enter your email');
    } else if (!_isValidEmail(email)) {
      emailErr = AppSettings.tr(
        'Email chưa đúng định dạng',
        'Invalid email format',
      );
    }

    if (password.isEmpty) {
      passwordErr = AppSettings.tr(
        'Vui lòng nhập mật khẩu',
        'Please enter your password',
      );
    }

    setState(() {
      _emailError = emailErr;
      _passwordError = passwordErr;
    });

    if (emailErr != null || passwordErr != null) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final UserModel user = await AuthService.instance.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      showAppSnackBar(
        context,
        AppSettings.tr(
          'Đăng nhập thành công (${user.roleLabel})',
          'Signed in successfully (${user.role})',
        ),
        backgroundColor: AppColors.of(context).success,
      );

      if (user.isAdmin) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const AdminDashboardScreen(),
          ),
          (route) => false,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const MainNavScreen(),
          ),
          (route) => false,
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Đã xảy ra lỗi khi đăng nhập. Vui lòng thử lại.',
          'Sign in failed. Please try again.',
        ),
        backgroundColor: AppColors.of(context).danger,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;

    return Scaffold(
      // Màu nền toàn màn hình
      backgroundColor: AppColors.backgroundOf(isDark),
      // ===============================
      // HEADER (Chỉ giữ tiêu đề Đăng nhập)
      // ===============================
      appBar: AppBar(
        title: Text(AppSettings.tr('Đăng nhập', 'Sign in')),
      ),

      // ===============================
      // BODY (Responsive: gọn trên điện thoại, căn giữa đẹp trên Chrome)
      // ===============================
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 650;
            final logoSize = isWide ? 84.0 : 88.0;
            final titleSize = isWide ? 24.0 : 22.0;
            final bodySize = isWide ? 14.5 : 14.0;
            final buttonHeight = isWide ? 50.0 : 48.0;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 20,
                  vertical: isWide ? 16 : 16,
                ),
                child: ConstrainedBox(
                  // Giới hạn chiều rộng tối đa trên màn hình máy tính để không bị kéo giãn
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    width: double.infinity,
                    // Trên Chrome bọc khung trắng nhẹ cho cân đối; trên điện thoại để nền phẳng thoáng
                    padding: isWide
                        ? const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 22,
                          )
                        : EdgeInsets.zero,
                    decoration: isWide
                        ? BoxDecoration(
                            color: AppColors.surfaceOf(isDark),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.borderOf(isDark),
                              width: 1,
                            ),
                          )
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Logo Study-S vector
                        Center(child: StudySLogo(size: logoSize)),
                        const SizedBox(height: 10),

                        // Tiêu đề chính
                        Text(
                          AppSettings.tr('Chào mừng trở lại', 'Welcome back'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: titleSize,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Mô tả ngắn
                        Text(
                          AppSettings.tr(
                            'Đăng nhập để tiếp tục lộ trình học tập của bạn.',
                            'Sign in to continue your learning journey.',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: bodySize,
                            color: AppColors.textSecondaryOf(isDark),
                            height: 1.35,
                          ),
                        ),
                        SizedBox(height: isWide ? 18 : 20),

                        // Nhãn & ô nhập Email
                        Text(
                          'Email',
                          style: TextStyle(
                            fontSize: isWide ? 14.5 : 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: TextStyle(
                            fontSize: isWide ? 15.5 : 14.5,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                          onChanged: (_) {
                            if (_emailError != null) {
                              setState(() => _emailError = null);
                            }
                          },
                          decoration: InputDecoration(
                            hintText: 'email@slearning.vn',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: isWide ? 16 : 14,
                            ),
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              size: isWide ? 22 : 20,
                              color: AppColors.textMutedOf(isDark),
                            ),
                            errorText: _emailError,
                          ),
                        ),
                        SizedBox(height: isWide ? 12 : 14),

                        // Nhãn & ô nhập Mật khẩu
                        Text(
                          AppSettings.tr('Mật khẩu', 'Password'),
                          style: TextStyle(
                            fontSize: isWide ? 14.5 : 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _passwordController,
                          obscureText: _hidePassword,
                          textInputAction: TextInputAction.done,
                          style: TextStyle(
                            fontSize: isWide ? 15.5 : 14.5,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                          onChanged: (_) {
                            if (_passwordError != null) {
                              setState(() => _passwordError = null);
                            }
                          },
                          onSubmitted: (_) => _handleLogin(),
                          decoration: InputDecoration(
                            hintText: '••••••••',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: isWide ? 16 : 14,
                            ),
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              size: isWide ? 22 : 20,
                              color: AppColors.textMutedOf(isDark),
                            ),
                            errorText: _passwordError,
                            suffixIcon: IconButton(
                              tooltip: _hidePassword
                                  ? AppSettings.tr(
                                      'Hiện mật khẩu',
                                      'Show password',
                                    )
                                  : AppSettings.tr(
                                      'Ẩn mật khẩu',
                                      'Hide password',
                                    ),
                              onPressed: () {
                                setState(() {
                                  _hidePassword = !_hidePassword;
                                });
                              },
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: isWide ? 22 : 20,
                                color: AppColors.textMutedOf(isDark),
                              ),
                            ),
                          ),
                        ),

                        // Liên kết Quên mật khẩu?
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ForgotPasswordScreen(),
                                ),
                              );
                            },
                            child: Text(
                              AppSettings.tr(
                                'Quên mật khẩu?',
                                'Forgot password?',
                              ),
                              style: TextStyle(
                                fontSize: isWide ? 14 : 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryOf(isDark),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: isWide ? 4 : 6),

                        // Nút Đăng nhập chính
                        SizedBox(
                          height: buttonHeight,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    AppSettings.tr('Đăng nhập', 'Sign in'),
                                    style: TextStyle(
                                      fontSize: isWide ? 16.5 : 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                        SizedBox(height: isWide ? 10 : 12),

                        // Liên kết sang Đăng ký
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              AppSettings.tr(
                                'Chưa có tài khoản?',
                                'No account yet?',
                              ),
                              style: TextStyle(
                                fontSize: bodySize,
                                color: AppColors.textSecondaryOf(isDark),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                AppSettings.tr('Đăng ký ngay', 'Register now'),
                                style: TextStyle(
                                  fontSize: bodySize,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryOf(isDark),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
