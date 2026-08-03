import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_media_mobile/presentation/views/auth/signup_view.dart';

void main() {
  Future<void> pumpSignup(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (context, child) => const MaterialApp(
            home: SignupView(_noop),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('signup form validates name, email and password', (tester) async {
    await pumpSignup(tester);

    // Submit empty form.
    await tester.tap(find.text('Sign Up'));
    await tester.pump();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('signup form rejects invalid email and short password',
      (tester) async {
    await pumpSignup(tester);

    // Fields are ordered: Name, Email, Password.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alice');
    await tester.enterText(fields.at(1), 'not-an-email');
    await tester.enterText(fields.at(2), '123');

    await tester.tap(find.text('Sign Up'));
    await tester.pump();

    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    // Name field is valid now.
    expect(find.text('Please enter your name'), findsNothing);
  });
}

void _noop() {}
