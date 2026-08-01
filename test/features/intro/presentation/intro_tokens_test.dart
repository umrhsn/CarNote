import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_nums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Intro module UI contracts (no runtime dependencies needed)', () {
    test('AppDimens exposes all Intro tokens', () {
      expect(AppDimens.sizedBox5, 5);
      expect(AppDimens.sizedBox40, 40);
      expect(AppDimens.sizedBox50, 50);
      expect(AppDimens.sizedBox200, 200);
      expect(AppDimens.borderRadius20, 20);
      expect(AppDimens.borderRadius25, 25);
      expect(AppDimens.languageCardWidth, 150);
      expect(AppDimens.languageCardHeight, 180);
      expect(AppDimens.languageCardFlagSize, 80);
      expect(AppDimens.elevatedCardElevation, 12);
      expect(AppDimens.selectedCardElevation, 24);
      expect(AppDimens.selectedCardBorderWidth, 3);
      expect(AppDimens.defaultCardBorderWidth, 1.5);
      expect(AppDimens.backdropBlurSigma, 18);
      expect(AppDimens.progressIndicatorLineHeight, 6);
    });

    test('AppNums exposes Intro animation durations', () {
      expect(AppNums.durationIntroCardPress, 100);
      expect(AppNums.durationIntroSlideTransition, 600);
      expect(AppNums.durationIntroPageScroll, 400);
    });
  });
}
