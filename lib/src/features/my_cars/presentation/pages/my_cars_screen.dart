import 'package:car_note/src/config/routes/app_routes.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/features/intro/presentation/cubit/locale_cubit.dart';
import 'package:car_note/src/features/my_cars/presentation/cubit/my_cars_cubit.dart';
import 'package:car_note/src/features/my_cars/presentation/widgets/my_cars_screen_widget.dart';
import 'package:car_note/src/features/my_cars/presentation/widgets/switch_lang_button_widget.dart';
import 'package:flutter/material.dart';

class MyCarsScreen extends StatefulWidget {
  const MyCarsScreen({super.key});

  @override
  State<MyCarsScreen> createState() => _MyCarsScreenState();
}

class _MyCarsScreenState extends State<MyCarsScreen> {
  late final MyCarsCubit cubit;

  @override
  void initState() {
    super.initState();
    cubit = MyCarsCubit.get(context)
      ..loadCars();
  }

  @override
  Widget build(BuildContext context) {
    final LocaleCubit localeCubit = LocaleCubit.get(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppDimens.appBarHeight80,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
          color: Theme
              .of(context)
              .colorScheme
              .onSurface,
        ),
        title: Row(
          children: [
            Text(
              AppStrings.myCarsTooltip(context),
              style: Theme
                  .of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme
                    .of(context)
                    .colorScheme
                    .onSurface,
              ),
            ),
            const Spacer(),
            SwitchLangButtonWidget(localeCubit: localeCubit)
          ],
        ),
      ),
      body: const MyCarsScreenWidget(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, Routes.carInfoRoute),
        icon: const Icon(Icons.add),
        label: Text(AppStrings.btnAddCar(context)),
      ),
    );
  }
}
