import 'package:car_note/src/core/extensions/media_query_values.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/widgets/texts/title_text.dart';
import 'package:car_note/src/features/intro/domain/entities/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PagerWidget extends StatelessWidget {
  final OnboardingPage data;

  const PagerWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppDimens.padding20.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildImageHero(context),
          SizedBox(height: AppDimens.sizedBox15.r),
          TitleText(text: data.title),
          SizedBox(height: AppDimens.sizedBox10.r),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppDimens.padding15.r),
            child: Text(
              data.subtitle,
              textAlign: TextAlign.center,
              style: Theme
                  .of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(
                color: AppColors.getHintColor(context),
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageHero(BuildContext context) {
    final double maxWidth = context.isTablet ? 380.w : 340.w;
    final double maxHeight = context.isTablet ? 400.h : 360.h;
    return SizedBox(
      width: maxWidth,
      height: maxHeight,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (Rect bounds) {
          return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.72, 0.88, 1.0],
            colors: [
              AppColors.getPrimaryColor(context).withValues(alpha: 1.0),
              AppColors.getPrimaryColor(context).withValues(alpha: 1.0),
              AppColors.getPrimaryColor(context).withValues(alpha: 0.4),
              AppColors.getPrimaryColor(context).withValues(alpha: 0.0),
            ],
          ).createShader(bounds);
        },
        child: Image.asset(data.image, fit: BoxFit.contain),
      ),
    );
  }
}
