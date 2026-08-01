import 'package:car_note/src/config/locale/app_localizations.dart';
import 'package:car_note/src/core/extensions/media_query_values.dart';
import 'package:car_note/src/core/services/app_tutorial/app_tour_service.dart';
import 'package:car_note/src/core/services/form_validation/form_validation.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_ids.dart';
import 'package:car_note/src/core/utils/app_keys.dart';
import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/core/utils/asset_manager.dart';
import 'package:car_note/src/core/widgets/ads/banner_ad_widget.dart';
import 'package:car_note/src/features/car_info/presentation/cubit/car_cubit.dart';
import 'package:car_note/src/features/car_info/presentation/widgets/car_type_text_form_field.dart';
import 'package:car_note/src/features/car_info/presentation/widgets/continue_button.dart';
import 'package:car_note/src/features/car_info/presentation/widgets/current_kilometer_text_form_field.dart';
import 'package:car_note/src/features/car_info/presentation/widgets/model_year_text_form_field.dart';
import 'package:car_note/src/features/car_info/presentation/widgets/switch_lang_button_widget.dart';
import 'package:car_note/src/features/intro/presentation/cubit/locale_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class CarInfoScreen extends StatefulWidget {
  const CarInfoScreen({super.key});

  @override
  State<CarInfoScreen> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<CarInfoScreen> {
  @override
  void initState() {
    super.initState();
    if (AppTourService.shouldBeginTour(
        prefsBoolKey: AppKeys.prefsBoolBeginCarInfoScreenTour)) {
      AppTourService.beginCarInfoScreenTour(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final LocaleCubit localeCubit = LocaleCubit.get(context);
    final CarCubit carCubit = CarCubit.get(context);
    final validator = Provider.of<FormValidation>(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppDimens.appBarHeight80,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.getPrimaryColor(context),
        titleSpacing: 0,
        title: Text(
          AppStrings.appName(context),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.fade,
          style: TextStyle(
            fontSize: AppDimens.titleLarge,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.15,
            color: Theme
                .of(context)
                .colorScheme
                .onSurface,
            fontFamily: LocaleCubit.currentLangCode == AppStrings.en
                ? AppStrings.fontFamilyEn
                : AppStrings.fontFamilyAr,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        actions: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppDimens.padding10.r),
            child: IconButton(
              onPressed: () =>
              AppLocalizations.of(context)!.isEnLocale
                  ? localeCubit.toArabic(context, showToast: true)
                  : localeCubit.toEnglish(context, showToast: true),
              tooltip: AppStrings.switchLangTooltip(context),
              icon: Icon(MdiIcons.translateVariant,
                  color: AppColors.getPrimaryColor(context)),
            ),
          ),
        ],
      ),
      extendBodyBehindAppBar: false,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      AppDimens.padding20.r,
                      AppDimens.padding10.r,
                      AppDimens.padding20.r,
                      AppDimens.padding30.r,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: AppDimens.sizedBox10.r),
                        _HeroVehicleCard(carCubit: carCubit),
                        SizedBox(height: AppDimens.sizedBox30.r),
                        _FormCard(
                            carCubit: carCubit, validator: validator),
                        SizedBox(height: AppDimens.sizedBox20.r),
                        ContinueButton(
                            validator: validator, carCubit: carCubit),
                        SizedBox(height: AppDimens.sizedBox30.r),
                      ],
                    ),
                  ),
                ),
                const BannerAdWidget(
                    androidAdUnitId: AppIDs.adUnitCarInfo),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: const EdgeInsets.only(top: 0),
              child: Opacity(
                opacity: 0,
                child: SwitchLangButtonWidget(localeCubit: localeCubit),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroVehicleCard extends StatelessWidget {
  const _HeroVehicleCard({required this.carCubit});

  final CarCubit carCubit;

  @override
  Widget build(BuildContext context) {
    final Color primary = AppColors.getPrimaryColor(context);
    final Color cardColor = AppColors.getCardNormalColor(context);
    final Color onSurface = Theme
        .of(context)
        .colorScheme
        .onSurface;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppDimens.padding20.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppDimens.borderRadius25.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.boxShadowLight.withValues(alpha: 0.35),
            blurRadius: 28.r,
            spreadRadius: 0.5,
            offset: const Offset(0, 6),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: context.isLight
              ? [
            cardColor,
            cardColor.withValues(alpha: 0.96),
          ]
              : [
            cardColor.withValues(alpha: 0.95),
            cardColor,
          ],
          stops: const [0.0, 1.0],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppDimens.borderRadius15.r),
            ),
            child: ClipRRect(
              borderRadius:
              BorderRadius.circular(AppDimens.borderRadius15.r),
              child: Image.asset(
                AssetManager.icon,
                fit: BoxFit.contain,
                width: 56.r,
                height: 56.r,
              ),
            ),
          ),
          SizedBox(width: AppDimens.sizedBox15.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.appName(context),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  style: TextStyle(
                    fontSize: AppDimens.labelLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColors.getHintColor(context),
                    letterSpacing: 0.5,
                    fontFamily: LocaleCubit.currentLangCode == AppStrings.en
                        ? AppStrings.fontFamilyEn
                        : AppStrings.fontFamilyAr,
                  ),
                ),
                SizedBox(height: AppDimens.sizedBox5.r),
                Text(
                  LocaleCubit.currentLangCode == AppStrings.en
                      ? 'Vehicle Profile'
                      : 'ملف السيارة',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  style: TextStyle(
                    fontSize: AppDimens.headlineSmall,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: onSurface,
                    letterSpacing: 0.3,
                    fontFamily: LocaleCubit.currentLangCode == AppStrings.en
                        ? AppStrings.fontFamilyEn
                        : AppStrings.fontFamilyAr,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.carCubit, required this.validator});

  final CarCubit carCubit;
  final FormValidation validator;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppDimens.padding15.r,
        AppDimens.padding20.r,
        AppDimens.padding15.r,
        AppDimens.padding10.r,
      ),
      decoration: BoxDecoration(
        color: AppColors.getCardNormalColor(context),
        borderRadius: BorderRadius.circular(AppDimens.borderRadius25.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.boxShadowLight.withValues(alpha: 0.22),
            blurRadius: 24.r,
            spreadRadius: 0.2,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          width: 1.2,
          color: Theme
              .of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: AppDimens.padding5.r,
                vertical: AppDimens.padding5.r),
            child: Text(
              LocaleCubit.currentLangCode == AppStrings.en
                  ? 'Vehicle Information'
                  : 'معلومات السيارة',
              style: TextStyle(
                fontSize: AppDimens.titleLarge,
                fontWeight: FontWeight.w800,
                color: Theme
                    .of(context)
                    .colorScheme
                    .onSurface,
                letterSpacing: 0.3,
                fontFamily: LocaleCubit.currentLangCode == AppStrings.en
                    ? AppStrings.fontFamilyEn
                    : AppStrings.fontFamilyAr,
              ),
            ),
          ),
          SizedBox(height: AppDimens.sizedBox8.r),
          CarTypeTextFormField(
              carCubit: carCubit, validator: validator),
          SizedBox(height: AppDimens.sizedBox5.r),
          ModelYearTextFormField(
              carCubit: carCubit, validator: validator),
          SizedBox(height: AppDimens.sizedBox5.r),
          CurrentKilometerTextFormField(
              carCubit: carCubit, validator: validator),
          SizedBox(height: AppDimens.sizedBox8.r),
        ],
      ),
    );
  }
}
