import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';
import 'package:social_media_mobile/core/theme/app_font.dart';
import 'package:social_media_mobile/presentation/navigation/route_names.dart';
import 'package:social_media_mobile/presentation/providers/auth_provider.dart';
import 'package:social_media_mobile/presentation/views/auth/widgets/button_auth.dart';
import 'package:social_media_mobile/presentation/views/auth/widgets/custom_text_field.dart';
import 'package:social_media_mobile/presentation/views/auth/widgets/social_login_buttons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/extension/context_extensions.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final VoidCallback show;

  const LoginScreen(this.show, {super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    // Dismiss keyboard before starting async work
    context.hideKeyboard();

    setState(() => _isLoading = true);
    final vm = ref.read(authVMProvider);

    try {
      await vm.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }

    if (!mounted) return;

    if (vm.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error!)),
      );
      return;
    }

    // Navigate to main screen and remove previous routes
    context.go(Routes.home);
  }

  void _handleSocialLogin(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sign in with $provider pressed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.0.r),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 60.r),

                // Title
                Text(
                  'Sign In',
                  style: Theme.of(context).textTheme.displayMedium,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                // Subtitle
                Text(
                  'Hi! Welcome back, you\'ve been missed',
                  style: AppFonts.subtitleMuted,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 40.h),

                CustomTextField(
                    label: "Email",
                    controller: _emailController,
                    hintText: "example@gmail.com",
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    }),

                SizedBox(height: 20.h),

                // Password field
                CustomTextField(
                  label: "Password",
                  controller: _passwordController,
                  hintText: "••••••••••••",
                  obscureText: !_isPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.grey[600],
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                // Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Forgot password pressed')),
                      );
                    },
                    child: Text(
                      'Forgot Password?',
                      style: AppFonts.primary14500,
                    ),
                  ),
                ),

                SizedBox(height: 30.h),

// Signin button
                ButtonAuth(
                  isLoading: _isLoading,
                  onPressed: _handleSignIn,
                  text: "Sign In",
                ),

                SizedBox(height: 30.h),

                // Or sign in with
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey[300])),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'Or sign in with',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.gray600),
                      ),
                    ),
                    const Expanded(child: Divider(color: AppColors.gray300)),
                  ],
                ),

                SizedBox(height: 30.h),

                // Social Login Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SocialButton(
                      icon: Icons.apple,
                      onPressed: () => _handleSocialLogin('Apple'),
                    ),
                    SizedBox(width: 20.w),
                    SocialButton(
                      icon: Icons.g_mobiledata,
                      onPressed: () => _handleSocialLogin('Google'),
                    ),
                    SizedBox(width: 20.w),
                    SocialButton(
                      icon: Icons.facebook,
                      onPressed: () => _handleSocialLogin('Facebook'),
                    ),
                  ],
                ),

                SizedBox(height: 40.h),

                // Sign Up Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Don\'t have an account? ',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.gray600),
                    ),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sign up pressed')),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: GestureDetector(
                        onTap: widget.show,
                        child: Text('Sign Up', style: AppFonts.primary14500),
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
  }
}
