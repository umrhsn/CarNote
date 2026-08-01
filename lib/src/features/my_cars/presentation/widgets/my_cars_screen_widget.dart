import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/core/widgets/indicators/custom_progress_indictor.dart';
import 'package:car_note/src/core/widgets/logo/logo_widget.dart';
import 'package:car_note/src/features/my_cars/domain/entities/car_list_item.dart';
import 'package:car_note/src/features/my_cars/presentation/cubit/my_cars_cubit.dart';
import 'package:car_note/src/features/my_cars/presentation/widgets/bottom_buttons_widget.dart';
import 'package:car_note/src/features/my_cars/presentation/widgets/my_cars_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyCarsScreenWidget extends StatelessWidget {
  const MyCarsScreenWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: BlocBuilder<MyCarsCubit, MyCarsState>(
              builder: (context, state) {
                final List<CarListItem> cars = MyCarsCubit
                    .get(context)
                    .cars;
                final CarListItem? activeCar =
                    MyCarsCubit
                        .get(context)
                        .activeCar;

                if (state is MyCarsLoading && cars.isEmpty) {
                  return const Center(child: CustomProgressIndicator());
                }

                if (state is MyCarsError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: AppDimens.padding30.r),
                      child: Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: Theme
                            .of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(
                          color: AppColors.getErrorColor(context),
                          height: 1.5,
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    SizedBox(height: AppDimens.sizedBox15.r),
                    const LogoWidget(),
                    SizedBox(height: AppDimens.sizedBox15.r),
                    if (cars.isEmpty)
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: AppDimens.padding30.r),
                            child: Text(
                              AppStrings.btnAddCar(context),
                              textAlign: TextAlign.center,
                              style: Theme
                                  .of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                color: AppColors.getHintColor(context),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      MyCarsList(cars: cars, activeCar: activeCar),
                  ],
                );
              },
            ),
          ),
          SizedBox(height: AppDimens.sizedBox15.r),
          const BottomButtonsWidget(),
        ],
      ),
    );
  }
}
