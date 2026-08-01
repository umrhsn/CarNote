import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_nums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LanguageSelectionWidget extends StatelessWidget {
  const LanguageSelectionWidget({
    super.key,
    required this.isSelected,
    required this.image,
    required this.animationController,
    required this.languageName,
    required this.languageNativeLabel,
  });

  final bool isSelected;
  final String image;
  final AnimationController animationController;
  final String languageName;
  final String languageNativeLabel;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius =
    BorderRadius.circular(AppDimens.borderRadius30.r);
    return SizedBox(
      width: AppDimens.languageCardWidth.w,
      height: AppDimens.languageCardHeight.h,
      child: AnimatedBuilder(
        animation: animationController,
        builder: (context, child) {
          final double tween =
              Tween<double>(begin: AppNums.tweenBegin, end: AppNums.tweenEnd)
                  .animate(
                CurvedAnimation(
                    parent: animationController,
                    curve: Curves.easeOutCubic),
              )
                  .value;
          final double elevation = isSelected
              ? AppDimens.selectedCardElevation.r
              : AppDimens.elevatedCardElevation.r;
          final Color borderColor = isSelected
              ? AppColors.getPrimaryColor(context)
              : Colors.transparent;
          final double borderWidth = isSelected
              ? AppDimens.selectedCardBorderWidth.w
              : AppDimens.defaultCardBorderWidth.w;
          return Transform.scale(
            scale: tween,
            child: AnimatedContainer(
              duration:
              const Duration(milliseconds: AppNums.durationIntroCardPress),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: AppColors.getCardNormalColor(context),
                borderRadius: borderRadius,
                border: Border.all(color: borderColor, width: borderWidth),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.boxShadowLight
                        .withValues(alpha: isSelected ? 0.35 : 0.18),
                    blurRadius: elevation,
                    offset: Offset(0, elevation * 0.4),
                    spreadRadius: 0.5,
                  ),
                ],
                gradient: isSelected
                    ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.getPrimaryColor(context)
                        .withValues(alpha: 0.04),
                    AppColors.getPrimaryColor(context)
                        .withValues(alpha: 0.12),
                  ],
                )
                    : null,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: AppDimens.padding15.r,
                vertical: AppDimens.padding15.r,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: AppDimens.languageCardFlagSize.w,
                    height: AppDimens.languageCardFlagSize.h,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius:
                        BorderRadius.circular(AppDimens.borderRadius20.r),
                        border: Border.all(
                          color: Colors.transparent,
                          width: AppDimens.defaultCardBorderWidth.w,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(AppDimens.padding8.r),
                        child: ClipRRect(
                          borderRadius:
                          BorderRadius.circular(AppDimens.borderRadius20.r),
                          child: Image.asset(image, fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    fit: FlexFit.loose,
                    child: Text(
                      languageName,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: Theme
                          .of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.getNormalTextColor(context),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: AppDimens.sizedBox5.r,
                    width: double.infinity,
                  ),
                  Flexible(
                    fit: FlexFit.loose,
                    child: Text(
                      languageNativeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: Theme
                          .of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(
                        color: isSelected
                            ? AppColors.getPrimaryColor(context)
                            : AppColors.getHintColor(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(
                        milliseconds: AppNums.durationIntroCardPress),
                    curve: Curves.easeOutCubic,
                    width: double.infinity,
                    height: AppDimens.sizedBox5.r,
                    decoration: BoxDecoration(
                      borderRadius:
                      BorderRadius.circular(AppDimens.borderRadius30.r),
                      color: isSelected
                          ? AppColors.getPrimaryColor(context)
                          : AppColors.boxShadowLight.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
