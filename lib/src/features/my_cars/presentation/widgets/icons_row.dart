import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/core/widgets/buttons/animated_icon_button.dart';
import 'package:car_note/src/features/my_cars/domain/entities/car_list_item.dart';
import 'package:car_note/src/features/my_cars/presentation/cubit/my_cars_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';

class IconsRow extends StatelessWidget {
  final CarListItem car;

  const IconsRow({
    super.key,
    required this.car,
  });

  @override
  Widget build(BuildContext context) {
    final MyCarsCubit cubit = MyCarsCubit.get(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedIconButton(
          icon: MdiIcons.pencil,
          onPressed: () => cubit.selectCar(car),
          tooltip: AppStrings.editCarDataTooltip(context),
        ),
        AnimatedIconButton(
          icon: MdiIcons.deleteForever,
          onPressed: () => cubit.deleteCar(car.id),
          tooltip: AppStrings.removeCarTooltip(context),
        ),
        AnimatedIconButton(
          icon: MdiIcons.share,
          onPressed: () => cubit.selectCar(car),
          tooltip: AppStrings.shareCarDataTooltip(context),
        ),
      ],
    );
  }
}
