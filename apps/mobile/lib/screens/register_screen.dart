import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../services/auth_service.dart';
import '../widgets/study_s_logo.dart';

// ===============================================================
// MÀN HÌNH ĐĂNG KÝ (RegisterScreen)
// Chuyển từ renderRegisterScreen() trong file HTML preview
// ===============================================================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _isLoading = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.') && !email.contains(' ');
  }

  // Kiểm tra dữ liệu và gọi Flask API đăng ký thật (POST /api/auth/register)
  // Backend không trả JWT khi đăng ký nên quay về LoginScreen để người dùng đăng nhập.
  Future<void> _handleRegister() async {
    if (_isLoading) return;

    final fullName = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    String? nameErr;
    String? emailErr;
    String? passwordErr;
    String? confirmErr;

    if (fullName.isEmpty) {
      nameErr = AppSettings.tr(
        'Vui lòng nhập họ và tên.',
        'Please enter your full name.',
      );
    } else if (fullName.length < 2) {
      nameErr = AppSettings.tr(
        'Họ và tên phải tối thiểu 2 ký tự.',
        'Full name must be at least 2 characters.',
      );
    }

    if (email.isEmpty) {
      emailErr = AppSettings.tr(
        'Vui lòng nhập email.',
        'Please enter your email.',
      );
    } else if (!_isValidEmail(email)) {
      emailErr = AppSettings.tr(
        'Email không đúng định dạng.',
        'Invalid email format.',
      );
    }

    if (password.isEmpty) {
      passwordErr = AppSettings.tr(
        'Vui lòng nhập mật khẩu.',
        'Please enter a password.',
      );
    } else if (password.length < 8) {
      passwordErr = AppSettings.tr(
        'Mật khẩu phải từ 8 ký tự trở lên.',
        'Password must be at least 8 characters.',
      );
    }

    if (confirmPassword.isEmpty) {
      confirmErr = AppSettings.tr(
        'Vui lòng nhập lại mật khẩu.',
        'Please confirm your password.',
      );
    } else if (confirmPassword != password) {
      confirmErr = AppSettings.tr(
        'Mật khẩu xác nhận không khớp.',
        'Passwords do not match.',
      );
    }

    setState(() {
      _nameError = nameErr;
      _emailError = emailErr;
      _passwordError = passwordErr;
      _confirmPasswordError = confirmErr;
    });

    if (nameErr != null ||
        emailErr != null ||
        passwordErr != null ||
        confirmErr != null) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.instance.register(
        fullName: fullName,
        email: email,
        password: password,
      );

      if (!mounted) return;

      showAppSnackBar(
        context,
        AppSettings.tr(
          'Đăng ký tài khoản thành công. Vui lòng đăng nhập.',
          'Account created successfully. Please sign in.',
        ),
        backgroundColor: AppColors.of(context).success,
      );

      Navigator.pop(context);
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
          'Đã xảy ra lỗi khi đăng ký. Vui lòng thử lại.',
          'Registration failed. Please try again.',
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
      // HEADER
      appBar: AppBar(
        title: Text(AppSettings.tr('Đăng ký tài khoản', 'Create account')),
      ),

      // BODY (Responsive: căn giữa đẹp trên Chrome, gọn trên điện thoại)
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 650;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 20,
                  vertical: isWide ? 28 : 20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    width: double.infinity,
                    padding: isWide ? const EdgeInsets.all(32) : EdgeInsets.zero,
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
                        // Logo Study-S đồng bộ với màn Đăng nhập
                        Center(child: StudySLogo(size: isWide ? 108 : 94)),
              const SizedBox(height: 10),
              Text(
                AppSettings.tr(
                  'Tạo tài khoản học viên',
                  'Create student account',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryOf(isDark),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppSettings.tr(
                  'Bắt đầu học tập cùng các khóa học trực tuyến trên Slearning.',
                  'Start learning with online courses on Slearning.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondaryOf(isDark),
                ),
              ),
              const SizedBox(height: 20),

              // 1. Họ và tên
              Text(
                AppSettings.tr('Họ và tên', 'Full name'),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryOf(isDark),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                decoration: InputDecoration(
                  hintText: AppSettings.tr('Nguyễn Văn A', 'Your full name'),
                  prefixIcon: Icon(
                    Icons.person_outline,
                    size: 20,
                    color: AppColors.textMutedOf(isDark),
                  ),
                  errorText: _nameError,
                ),
              ),
              const SizedBox(height: 12),

              // 2. Email
              Text(
                'Email',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryOf(isDark),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_emailError != null) setState(() => _emailError = null);
                },
                decoration: InputDecoration(
                  hintText: 'email@slearning.vn',
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    size: 20,
                    color: AppColors.textMutedOf(isDark),
                  ),
                  errorText: _emailError,
                ),
              ),
              const SizedBox(height: 12),

              // 3. Mật khẩu
              Text(
                AppSettings.tr('Mật khẩu', 'Password'),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryOf(isDark),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_passwordError != null) {
                    setState(() => _passwordError = null);
                  }
                },
                decoration: InputDecoration(
                  hintText: AppSettings.tr(
                    'Tối thiểu 8 ký tự',
                    'At least 8 characters',
                  ),
                  prefixIcon: Icon(
                    Icons.lock_outline,
                    size: 20,
                    color: AppColors.textMutedOf(isDark),
                  ),
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    tooltip: _hidePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    onPressed: () {
                      setState(() => _hidePassword = !_hidePassword);
                    },
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.textMutedOf(isDark),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 4. Nhập lại mật khẩu
              Text(
                AppSettings.tr('Nhập lại mật khẩu', 'Confirm password'),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryOf(isDark),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _confirmPasswordController,
                obscureText: _hideConfirmPassword,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_confirmPasswordError != null) {
                    setState(() => _confirmPasswordError = null);
                  }
                },
                onSubmitted: (_) => _handleRegister(),
                decoration: InputDecoration(
                  hintText: AppSettings.tr(
                    'Xác nhận mật khẩu',
                    'Re-enter password',
                  ),
                  prefixIcon: Icon(
                    Icons.lock_outline,
                    size: 20,
                    color: AppColors.textMutedOf(isDark),
                  ),
                  errorText: _confirmPasswordError,
                  suffixIcon: IconButton(
                    tooltip: _hideConfirmPassword
                        ? 'Hiện mật khẩu'
                        : 'Ẩn mật khẩu',
                    onPressed: () {
                      setState(
                        () => _hideConfirmPassword = !_hideConfirmPassword,
                      );
                    },
                    icon: Icon(
                      _hideConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.textMutedOf(isDark),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Nút Tạo tài khoản
              SizedBox(
                height: AppStyles.buttonHeight,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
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
                          AppSettings.tr('Tạo tài khoản', 'Create account'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),

              // Liên kết quay lại Đăng nhập
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    AppSettings.tr(
                      'Đã có tài khoản?',
                      'Already have an account?',
                    ),
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondaryOf(isDark),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      AppSettings.tr('Đăng nhập', 'Sign in'),
                      style: TextStyle(
                        fontSize: 13.5,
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
