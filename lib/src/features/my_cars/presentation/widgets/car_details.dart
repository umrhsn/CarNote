import 'package:car_note/src/core/extensions/media_query_values.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/features/my_cars/domain/entities/car_list_item.dart';
import 'package:car_note/src/features/my_cars/presentation/widgets/car_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CarDetails extends StatelessWidget {
  final CarListItem car;

  const CarDetails({
    super.key,
    required this.car,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = car.isActive;
    final Color accentColor = isActive
        ? AppColors.getSuccessColor(context)
        : AppColors.getPrimaryColor(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.max,
      children: [
        Container(
          width: context.isTablet ? 56.r : 48.r,
          height: context.isTablet ? 56.r : 48.r,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppDimens.borderRadius15.r),
          ),
          child: Icon(
            MdiIcons.carSide,
            color: accentColor,
            size: context.isTablet ? 34.sp : 30.sp,
          ),
        ),
        SizedBox(width: AppDimens.sizedBox10.r),
        Expanded(child: CarData(car: car)),
      ],
    );
  }
}
