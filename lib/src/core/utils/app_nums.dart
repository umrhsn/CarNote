class AppNums {
  /// Animations
  static const double animationSplashBegin = 1.0;
  static const double animationSplashEnd = 0.2;

  static const double tweenBegin = 1.0;
  static const double tweenEnd = 0.9;

  /// Text Inputs
  static const int lengthLimit4 = 4; // model year text field
  static const int lengthLimit7 = 7; // change interval text field
  static const int lengthLimit9 =
      9; // current kilometer and last changed text fields

  /// Durations
  static const int durationForwardButtonAnimation = 150; // milliseconds
  static const int durationReverseButtonAnimation = 200; // milliseconds
  static const int durationSplashDelay = 0; // seconds
  static const int durationOnboarding = 5; // seconds
  static const int durationCardAnimation = 375; // milliseconds
  static const int durationToastShort = 2; // seconds
  static const int durationToastLong = 7; // seconds
  static const int durationTutorialDelay = 1; // seconds

  /// Intro-specific durations (milliseconds)
  static const int durationIntroCardPress = 100;
  static const int durationIntroSlideTransition = 600;
  static const int durationIntroPageScroll = 400;

  /// Opacities
  static const double tutorialOpacityShadow = 0.5;

  /// Filters
  static const double tutorialImageFilterSigmaX = 8;
  static const double tutorialImageFilterSigmaY = 8;
}
