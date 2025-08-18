import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:social_media_mobile/presentation/providers/auth_provider.dart';

class SignupView extends ConsumerStatefulWidget {
  final VoidCallback show;
  const SignupView(this.show, {super.key});

  @override
  ConsumerState<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends ConsumerState<SignupView> {
  final email = TextEditingController();
  final password = TextEditingController();
  final bio = TextEditingController();
  final username = TextEditingController();
  final passwordConfirm = TextEditingController();

  final FocusNode emailF = FocusNode();
  final FocusNode passwordF = FocusNode();
  final FocusNode bioF = FocusNode();
  final FocusNode usernameF = FocusNode();
  final FocusNode passwordConfirmF = FocusNode();

  String? localError;

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(authVMProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(width: 96.w, height: 30.h),
            Center(child: Image.asset('images/logo_apple.png')),
            SizedBox(height: 60.h),
            SizedBox(height: 120.h),
            _textField(email, Icons.email, 'Email', emailF),
            SizedBox(height: 15.h),
            _textField(username, Icons.person, 'Username', usernameF),
            SizedBox(height: 10.h),
            _textField(bio, Icons.abc, 'Bio', bioF),
            SizedBox(height: 10.h),
            _textField(password, Icons.lock, 'Password', passwordF,
                obscure: true),
            SizedBox(height: 10.h),
            _textField(passwordConfirm, Icons.lock, 'PasswordConfirm',
                passwordConfirmF,
                obscure: true),
            if (localError != null || vm.error != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                child: Text(
                  localError ?? vm.error ?? '',
                  style: TextStyle(color: Colors.red, fontSize: 12.sp),
                ),
              ),
            SizedBox(height: 20.h),
            _signupBtn(vm),
            SizedBox(height: 10.h),
            _haveAccount(),
          ],
        ),
      ),
    );
  }

  Widget _haveAccount() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('You had account?',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey)),
          GestureDetector(
            onTap: widget.show,
            child: Text(' Login',
                style: TextStyle(
                    fontSize: 15.sp,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _signupBtn(vm) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: GestureDetector(
        onTap: vm.loading ? null : _onSignup,
        child: Container(
          alignment: Alignment.center,
          width: double.infinity,
          height: 44.h,
          decoration: BoxDecoration(
            color: vm.loading ? Colors.grey : Colors.black,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: vm.loading
              ? SizedBox(
                  height: 24.h,
                  width: 24.h,
                  child: const CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : Text('Sign up',
                  style: TextStyle(
                      fontSize: 23.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Future<void> _onSignup() async {
    setState(() => localError = null);
    if (password.text.trim() != passwordConfirm.text.trim()) {
      setState(() => localError = 'Passwords do not match');
      return;
    }
    final vm = ref.read(authVMProvider);

    await vm.register(
      email.text.trim(),
      password.text.trim(),
      username.text.trim(),
      bio.text.trim(),
    );

    if (vm.error == null) {
      // Optionally navigate or switch back to login view
      widget.show();
    }
  }

  Widget _textField(TextEditingController controller, IconData icon,
      String type, FocusNode focusNode,
      {bool obscure = false}) {
    return Container(
      height: 44.h,
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(5.r)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: TextField(
          obscureText: obscure,
          style: TextStyle(fontSize: 18.sp, color: Colors.black),
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            hintText: type,
            prefixIcon: Icon(icon,
                color: focusNode.hasFocus ? Colors.black : Colors.grey),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: BorderSide(color: Colors.grey, width: 2.w)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: BorderSide(color: Colors.black, width: 2.w)),
          ),
        ),
      ),
    );
  }
}
