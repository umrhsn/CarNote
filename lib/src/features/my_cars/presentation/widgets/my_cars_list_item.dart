import 'package:car_note/src/core/extensions/media_query_values.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/features/my_cars/domain/entities/car_list_item.dart';
import 'package:car_note/src/features/my_cars/presentation/widgets/car_details.dart';
import 'package:car_note/src/features/my_cars/presentation/widgets/icons_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyCarsListItem extends StatelessWidget {
  final CarListItem car;
  final bool isActive;

  const MyCarsListItem({
    super.key,
    required this.car,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final Color cardColor = isActive
        ? AppColors.getCardSuccessColor(context)
        : AppColors.getCardNormalColor(context);

    final Color borderColor =
    isActive ? AppColors.getSuccessColor(context) : Colors.transparent;

    final double elevation = isActive
        ? AppDimens.selectedCardElevation.r
        : AppDimens.elevatedCardElevation.r;

    final shadowColor = AppColors.boxShadowLight.withValues(alpha: 0.22);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimens.padding5.r,
        vertical: AppDimens.padding8.r,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Card(
            elevation: elevation,
            shadowColor: shadowColor,
            color: cardColor,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.borderRadius20.r),
              side: BorderSide(
                color: borderColor,
                width: isActive
                    ? AppDimens.selectedCardBorderWidth.w
                    : AppDimens.defaultCardBorderWidth.w,
              ),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppDimens.padding15.r,
                vertical: AppDimens.padding15.r,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: CarDetails(car: car)),
                    SizedBox(width: AppDimens.sizedBox10.r),
                    IconsRow(car: car),
                  ],
                ),
              ),
            ),
          ),
          if (isActive)
            Positioned(
              top: -AppDimens.padding8.r,
              right: Directionality.of(context) == TextDirection.rtl
                  ? null
                  : AppDimens.padding15.r,
              left: Directionality.of(context) == TextDirection.rtl
                  ? AppDimens.padding15.r
                  : null,
              child: _buildActiveBadge(context),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveBadge(BuildContext context) {
    final Color successColor = AppColors.getSuccessColor(context);
    final Color onPrimary =
    context.isLight ? Colors.white : const Color(0xff052E16);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimens.padding10.r,
        vertical: AppDimens.padding5.r,
      ),
      decoration: BoxDecoration(
        color: successColor,
        borderRadius: BorderRadius.circular(AppDimens.borderRadius10.r),
        boxShadow: [
          BoxShadow(
            color: successColor.withValues(alpha: 0.30),
            blurRadius: AppDimens.elevatedCardElevation.r,
            offset: Offset(0, AppDimens.elevatedCardElevation.r * 0.35),
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: AppDimens.labelLarge.sp,
            color: onPrimary,
          ),
          SizedBox(width: AppDimens.sizedBox5.r),
          Text(
            AppStrings.myCarsTooltip(context),
            style: Theme
                .of(context)
                .textTheme
                .labelLarge
                ?.copyWith(
              fontWeight: FontWeight.w700,
              color: onPrimary,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
