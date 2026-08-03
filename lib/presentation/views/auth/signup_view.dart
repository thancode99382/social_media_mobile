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

class SignupView extends ConsumerStatefulWidget {
  final VoidCallback show;

  const SignupView(this.show, {super.key});

  @override
  ConsumerState<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends ConsumerState<SignupView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSignOn() async {
    if (!_formKey.currentState!.validate()) return;

    // Dismiss keyboard before starting async work
    context.hideKeyboard();

    setState(() => _isLoading = true);
    final vm = ref.read(authVMProvider);

    await vm.register(
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _nameController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (vm.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error!)),
      );
      return;
    }

    // Registration auto-logs the user in (see AuthVM.register), so go
    // straight to the home screen.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Welcome to Zutto!')),
    );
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
                SizedBox(height: 10.h),

                // Title
                Text(
                  'Create Account',
                  style: Theme.of(context).textTheme.displayMedium,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                // Subtitle
                Text(
                  'I\'ll your information below or register with your social account',
                  style: AppFonts.subtitleMuted,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 30.h),

                // name field
                CustomTextField(
                    label: "Name",
                    controller: _nameController,
                    hintText: "Micah Jordan",
                    keyboardType: TextInputType.name,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    }),

                SizedBox(height: 15.h),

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

                SizedBox(height: 15.h),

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

                SizedBox(height: 12.h),

                // Forgot Password

                SizedBox(height: 30.h),

// Signin button
                ButtonAuth(
                  isLoading: _isLoading,
                  onPressed: _handleSignOn,
                  text: "Sign Up",
                ),

                SizedBox(height: 30.h),

                // Or sign in with
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey[300])),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Or sign in with',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.gray600),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey[300])),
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
                    const SizedBox(width: 20),
                    SocialButton(
                      icon: Icons.g_mobiledata,
                      onPressed: () => _handleSocialLogin('Google'),
                    ),
                    const SizedBox(width: 20),
                    SocialButton(
                      icon: Icons.facebook,
                      onPressed: () => _handleSocialLogin('Facebook'),
                    ),
                  ],
                ),

                SizedBox(height: 40.h),

                // Sign In Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.gray600),
                    ),
                    TextButton(
                      onPressed: widget.show,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text('Sign In', style: AppFonts.primary14500),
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
