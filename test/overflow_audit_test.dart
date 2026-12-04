import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pediacare/features/auth/choose_role_screen.dart';
import 'package:pediacare/features/auth/doctor_register_screen.dart';
import 'package:pediacare/features/auth/login_screen.dart';
import 'package:pediacare/features/auth/onboarding_flow_screen.dart';
import 'package:pediacare/features/auth/onboarding_screen.dart';
import 'package:pediacare/features/auth/register_screen.dart';

void main() {
  Future<void> pumpAtSize(
    WidgetTester tester,
    Widget child,
    Size size, {
    double textScale = 1.0,
    EdgeInsets viewInsets = EdgeInsets.zero,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = FakeViewPadding(
      bottom: viewInsets.bottom,
      top: viewInsets.top,
      left: viewInsets.left,
      right: viewInsets.right,
    );
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, w) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: w!,
          ),
          home: child,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('Auth screens do not overflow on 360x640 or 320x568', (tester) async {
    for (final size in [const Size(360, 640), const Size(320, 568)]) {
      await pumpAtSize(tester, const ChooseRoleScreen(), size, textScale: 1.15);
      await pumpAtSize(tester, const LoginScreen(role: 'parent'), size, textScale: 1.15);
      await pumpAtSize(
        tester,
        const LoginScreen(role: 'parent'),
        size,
        viewInsets: const EdgeInsets.only(bottom: 260),
      );
      await pumpAtSize(tester, const LoginScreen(role: 'doctor'), size, textScale: 1.15);
      await pumpAtSize(tester, const RegisterScreen(), size, textScale: 1.15);
      await pumpAtSize(tester, const DoctorRegisterScreen(), size, textScale: 1.15);
      await pumpAtSize(tester, const OnboardingScreen(), size, textScale: 1.15);
      await pumpAtSize(tester, const OnboardingFlowScreen(), size, textScale: 1.15);
    }
  });
}
