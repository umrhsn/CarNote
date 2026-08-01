import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_nums.dart';
import 'package:car_note/src/features/my_cars/domain/entities/car_list_item.dart';
import 'package:car_note/src/features/my_cars/presentation/widgets/my_cars_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class MyCarsList extends StatelessWidget {
  final List<CarListItem> cars;
  final CarListItem? activeCar;

  const MyCarsList({
    super.key,
    required this.cars,
    required this.activeCar,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      fit: FlexFit.tight,
      child: AnimationLimiter(
        child: ClipRRect(
          borderRadius:
              BorderRadius.all(Radius.circular(AppDimens.borderRadius20.r)),
          child: ListView.builder(
            padding: EdgeInsetsDirectional.symmetric(
              vertical: AppDimens.padding5.r,
              horizontal: AppDimens.padding10.r,
            ),
            itemCount: cars.length,
            itemBuilder: (context, index) {
              final CarListItem car = cars[index];
              final bool isActive = activeCar?.id == car.id;
              return AnimationConfiguration.staggeredList(
                position: index,
                duration:
                    const Duration(milliseconds: AppNums.durationCardAnimation),
                child: SlideAnimation(
                  child: FadeInAnimation(
                    child: MyCarsListItem(car: car, isActive: isActive),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
