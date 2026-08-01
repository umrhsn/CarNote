import 'package:car_note/src/core/extensions/media_query_values.dart';
import 'package:car_note/src/core/extensions/string_helper.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/features/my_cars/domain/entities/car_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CarData extends StatelessWidget {
  final CarListItem car;

  const CarData({
    super.key,
    required this.car,
  });

  @override
  Widget build(BuildContext context) {
    final String title = car.displayName;
    final String kmLabel = AppStrings.currentKmLabel(context);
    final String modelYearLabel = AppStrings.modelYearHint(context);
    final String formattedKm = car.currentKm.toThousands();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme
              .of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
            fontSize: context.isTablet
                ? AppDimens.bodyLarge
                : AppDimens.titleLarge,
          ),
        ),
        SizedBox(height: AppDimens.sizedBox5.r),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$modelYearLabel  ',
                style: Theme
                    .of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(
                  color: AppColors.getHintColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: '${car.modelYear}  •  ',
                style: Theme
                    .of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(
                  color: AppColors.getNormalTextColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: '$kmLabel  ',
                style: Theme
                    .of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(
                  color: AppColors.getHintColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: '$formattedKm ${AppStrings.km(context)}',
                style: Theme
                    .of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(
                  color: AppColors.getNormalTextColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
