import 'package:car_note/src/core/extensions/media_query_values.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_ids.dart';
import 'package:car_note/src/core/utils/app_nums.dart';
import 'package:car_note/src/core/utils/asset_manager.dart';
import 'package:car_note/src/core/widgets/ads/banner_ad_widget.dart';
import 'package:car_note/src/features/intro/presentation/cubit/locale_cubit.dart';
import 'package:car_note/src/features/intro/presentation/widgets/language_selection_screen_widgets/choose_language_text_widget.dart';
import 'package:car_note/src/features/intro/presentation/widgets/language_selection_screen_widgets/continue_button_widget.dart';
import 'package:car_note/src/features/intro/presentation/widgets/language_selection_screen_widgets/language_selection_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _arAnimationController;
  late AnimationController _enAnimationController;
  bool _arSelected = false;
  bool _enSelected = false;

  @override
  void initState() {
    super.initState();
    _arAnimationController = AnimationController(
        vsync: this,
        duration: const Duration(
            milliseconds: AppNums.durationForwardButtonAnimation));
    _enAnimationController = AnimationController(
        vsync: this,
        duration: const Duration(
            milliseconds: AppNums.durationForwardButtonAnimation));
  }

  @override
  void dispose() {
    _arAnimationController.dispose();
    _enAnimationController.dispose();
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
          SafeArea(
            bottom: false,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding:
                    EdgeInsets.symmetric(horizontal: AppDimens.padding20.r),
                    child: ConstrainedBox(
                      constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const ChooseLanguageTextWidget(),
                            _buildLangCards(context),
                            SizedBox(height: AppDimens.sizedBox20.r),
                            ContinueButtonWidget(
                                arSelected: _arSelected,
                                enSelected: _enSelected),
                            SizedBox(height: AppDimens.sizedBox80.r),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: BannerAdWidget(androidAdUnitId: AppIDs.adUnitLangSelection),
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
          right: -AppDimens.sizedBox100.r,
          child: Container(
            width: AppDimens.sizedBox200.r * 2,
            height: AppDimens.sizedBox200.r * 2,
            decoration: BoxDecoration(
              color: AppColors.getPrimaryColor(context).withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -AppDimens.sizedBox100.r,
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
      ],
    );
  }

  Widget _buildLangCards(BuildContext context) {
    final double width = context.isTablet ? 190.w : 190.h;
    return SizedBox(
      width: width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildArLangWidget(context),
          SizedBox(width: AppDimens.sizedBox20.r),
          _buildEnLangWidget(context),
        ],
      ),
    );
  }

  Widget _buildArLangWidget(BuildContext context) =>
      InkWell(
        highlightColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        borderRadius: BorderRadius.circular(AppDimens.borderRadius30.r),
        onTap: () {
          _triggerAnimation(controller: _arAnimationController);
          setState(() {
            _arSelected = true;
            _enSelected = false;
          });
          LocaleCubit.get(context).toArabic(context, showToast: false);
        },
        child: LanguageSelectionWidget(
          isSelected: _arSelected,
          image: AssetManager.ar,
          animationController: _arAnimationController,
          languageName: 'Arabic',
          languageNativeLabel: 'العربية',
        ),
      );

  Widget _buildEnLangWidget(BuildContext context) =>
      InkWell(
        highlightColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        borderRadius: BorderRadius.circular(AppDimens.borderRadius30.r),
        onTap: () {
          _triggerAnimation(controller: _enAnimationController);
          setState(() {
            _arSelected = false;
            _enSelected = true;
          });
          LocaleCubit.get(context).toEnglish(context, showToast: false);
        },
        child: LanguageSelectionWidget(
          isSelected: _enSelected,
          image: AssetManager.en,
          animationController: _enAnimationController,
          languageName: 'English',
          languageNativeLabel: 'English',
        ),
      );

  void _triggerAnimation({required AnimationController controller}) {
    controller.forward();
    Future.delayed(
        const Duration(milliseconds: AppNums.durationReverseButtonAnimation),
            () => controller.reverse());
  }
}
