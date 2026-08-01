import 'dart:async';

import 'package:car_note/src/config/routes/app_routes.dart';
import 'package:car_note/src/core/extensions/media_query_values.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_ids.dart';
import 'package:car_note/src/core/utils/app_lists.dart';
import 'package:car_note/src/core/utils/app_nums.dart';
import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/core/widgets/ads/banner_ad_widget.dart';
import 'package:car_note/src/core/widgets/buttons/animated_button.dart';
import 'package:car_note/src/core/widgets/buttons/animated_icon_button.dart';
import 'package:car_note/src/features/intro/presentation/widgets/onboarding_screen/pager_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  late Timer _sliderTimer;
  int _currentShowIndex = 0;

  @override
  void initState() {
    super.initState();
    _sliderTimer = Timer.periodic(
        const Duration(seconds: AppNums.durationOnboarding), (timer) {
      final int next = (_currentShowIndex + 1) % AppLists.onboardingPagesCount;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: AppNums.durationIntroPageScroll),
        curve: Curves.fastOutSlowIn,
      );
    });
  }

  @override
  void dispose() {
    _sliderTimer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildBackgroundAccent(),
          Column(
            children: [
              SizedBox(height: context.paddingTop),
              _buildTopActions(),
              Expanded(child: _buildPager(context)),
              _buildPageIndicator(),
              _buildPageButtons(context),
              const BannerAdWidget(androidAdUnitId: AppIDs.adUnitOnboarding),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundAccent() {
    return Stack(
      children: [
        Positioned(
          top: -AppDimens.sizedBox100.r,
          left: -AppDimens.sizedBox100.r,
          child: Container(
            width: AppDimens.sizedBox200.r * 2,
            height: AppDimens.sizedBox200.r * 2,
            decoration: BoxDecoration(
              color: AppColors.getSuccessColor(context).withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -AppDimens.sizedBox100.r,
          right: -AppDimens.sizedBox100.r,
          child: Container(
            width: AppDimens.sizedBox200.r * 2,
            height: AppDimens.sizedBox200.r * 2,
            decoration: BoxDecoration(
              color: AppColors.getWarningColor(context).withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopActions() {
    final bool isLast = _currentShowIndex == AppLists.onboardingPagesCount - 1;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppDimens.padding15.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AnimatedOpacity(
            opacity: _currentShowIndex > 0 ? 1 : 0,
            duration:
            const Duration(milliseconds: AppNums.durationIntroCardPress),
            child: AnimatedIconButton(
              icon: Icons.arrow_back_ios_new,
              onPressed: () {
                if (_currentShowIndex > 0) {
                  _pageController.animateToPage(
                    _currentShowIndex - 1,
                    duration: const Duration(
                        milliseconds: AppNums.durationIntroPageScroll),
                    curve: Curves.fastOutSlowIn,
                  );
                }
              },
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pushReplacementNamed(context, Routes.carInfoRoute),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimens.padding15.r,
                vertical: AppDimens.padding10.r,
              ),
              foregroundColor: AppColors.getHintColor(context),
            ),
            child: Text(
              isLast ? '' : AppStrings.skip(context),
              style: Theme
                  .of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Padding _buildPageButtons(BuildContext context) {
    final bool isLast = _currentShowIndex == AppLists.onboardingPagesCount - 1;
    return Padding(
      padding: EdgeInsets.all(AppDimens.padding20.r),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: isLast
                      ? AnimatedButton(
                    text: AppStrings.btnContinue(context),
                    onPressed: () =>
                        Navigator.pushReplacementNamed(
                            context, Routes.carInfoRoute),
                  )
                      : AnimatedButton(
                    text: AppStrings.btnContinue(context),
                    onPressed: () {
                      _pageController.nextPage(
                        duration: const Duration(
                            milliseconds:
                            AppNums.durationIntroPageScroll),
                        curve: Curves.fastOutSlowIn,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  SmoothPageIndicator _buildPageIndicator() =>
      SmoothPageIndicator(
        controller: _pageController,
        count: AppLists
            .onboardingPages(context)
            .length,
        onDotClicked: (index) =>
            _pageController.animateToPage(
              index,
              duration:
              const Duration(milliseconds: AppNums.durationIntroPageScroll),
              curve: Curves.fastOutSlowIn,
            ),
        effect: WormEffect(
          activeDotColor: AppColors.getPrimaryColor(context),
          dotColor: AppColors.getHintColor(context).withAlpha(100),
          dotHeight: AppDimens.progressIndicatorLineHeight.r,
          dotWidth: AppDimens.sizedBox20.r,
          spacing: AppDimens.sizedBox15.r,
        ),
      );

  PageView _buildPager(BuildContext context) =>
      PageView(
        controller: _pageController,
        pageSnapping: true,
        onPageChanged: (index) => setState(() => _currentShowIndex = index),
        scrollDirection: Axis.horizontal,
        children: List.generate(
          AppLists.onboardingPagesCount,
              (index) =>
              PagerWidget(data: AppLists.onboardingPages(context)[index]),
        ),
      );
}
