import 'package:car_note/src/config/locale/app_localizations_setup.dart';
import 'package:car_note/src/core/widgets/texts/title_text.dart';
import 'package:car_note/src/features/intro/domain/entities/onboarding_page.dart';
import 'package:car_note/src/features/intro/presentation/widgets/onboarding_screen/pager_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PagerWidget smoke — renders TitleText, Image, ShaderMask',
      (WidgetTester tester) async {
    const OnboardingPage fakePage = OnboardingPage(
      title: 'Welcome',
      subtitle: 'Test subtitle',
      image: 'assets/images/icon.png',
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        builder: (context, child) {
          return MaterialApp(
            localizationsDelegates:
                AppLocalizationsSetup.localizationsDelegates,
            supportedLocales: AppLocalizationsSetup.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: PagerWidget(data: fakePage),
            ),
          );
        },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(TitleText), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(ShaderMask), findsOneWidget);
  });
}
