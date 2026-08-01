import 'package:car_note/src/core/database/database_helper.dart';
import 'package:car_note/src/core/services/form_validation/form_validation.dart';
import 'package:car_note/src/core/services/text_input_formatters/thousand_separator_input_formatter.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_nums.dart';
import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/core/widgets/text_fields/custom_text_form_field.dart';
import 'package:car_note/src/features/car_info/presentation/cubit/car_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CurrentKilometerTextFormField extends StatelessWidget {
  const CurrentKilometerTextFormField({
    super.key,
    required this.carCubit,
    required this.validator,
  });

  final CarCubit carCubit;
  final FormValidation validator;

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: carCubit.currentKmController,
      focusNode: carCubit.currentKmFocus,
      textAlign: TextAlign.start,
      textInputAction: TextInputAction.done,
      labelText: AppStrings.currentKmLabel(context),
      hintText: AppStrings.currentKmCarInfoScreenHint(context),
      inputFormatters: [
        LengthLimitingTextInputFormatter(AppNums.lengthLimit9),
        FilteringTextInputFormatter.digitsOnly,
        ThousandSeparatorInputFormatter(),
      ],
      style: TextStyle(fontFamily: AppStrings.fontFamily),
      validationItem: validator.currentKm,
      validateItemForm: (value) =>
          validator.validateCurrentKmForm(value, context),
      onFieldSubmitted: (_) =>
          DatabaseHelper.writeCarData(context).then((value) {
            if (!context.mounted) return;
            carCubit.navigateToConsumablesScreen(context);
          }),
      prefixIcon: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppDimens.padding15.r),
        child: Icon(MdiIcons.speedometer,
            size: AppDimens.titleLarge.sp,
            color: carCubit.currentKmFocus.hasFocus
                ? AppColors.getTextFieldBorderAndLabelFocused(context)
                : AppColors.getTextFieldBorderAndLabel(context)),
      ),
      suffixIcon: Padding(
        padding: EdgeInsetsDirectional.only(end: AppDimens.padding15.r),
        child: Center(
          widthFactor: 1,
          child: Text(
            AppStrings.km(context),
            style: TextStyle(
              fontSize: AppDimens.labelLarge,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: AppColors.getTextFieldBorderAndLabel(context),
              fontFamily: AppStrings.fontFamily,
            ),
          ),
        ),
      ),
    );
  }
}
