import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:instivra_student_mobile_app/screens/landing_screen.dart';
import 'package:instivra_student_mobile_app/services/auth_service.dart';

void main() {
  testWidgets('Landing screen renders Student portal CTA and navigates to Login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authService = AuthService();

    await tester.pumpWidget(
      MaterialApp(
        home: LandingScreen(authService: authService),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Instivra'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Sign In to Workspace'), findsOneWidget);
    expect(
      find.text('Sign in to your Instivra student workspace.'),
      findsOneWidget,
    );
  });
}
