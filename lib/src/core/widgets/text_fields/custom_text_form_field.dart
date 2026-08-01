import 'package:car_note/src/core/services/form_validation/validation_item.dart';
import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:car_note/src/core/utils/app_input_borders.dart';
import 'package:car_note/src/core/utils/app_strings.dart';
import 'package:car_note/src/features/intro/presentation/cubit/locale_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final String? labelText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextAlign textAlign;
  final List<TextInputFormatter>? inputFormatters;
  final ValidationItem? validationItem;
  final void Function(String? value)? validateItemForm;
  final void Function()? onEditingComplete;
  final void Function(String)? onFieldSubmitted;
  final String? Function(String?)? validator;
  final TextStyle? style;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  const CustomTextFormField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.hintText,
    this.labelText,
    this.keyboardType = TextInputType.number,
    this.textInputAction = TextInputAction.next,
    this.textAlign = TextAlign.center,
    this.inputFormatters,
    this.onEditingComplete,
    this.validationItem,
    this.validateItemForm,
    this.onFieldSubmitted,
    this.validator,
    this.style,
    this.prefixIcon,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasError = validationItem?.error != null;
    final Color borderLabelColor = hasError
        ? AppColors.getErrorColor(context)
        : (focusNode?.hasFocus ?? false)
        ? AppColors.getTextFieldBorderAndLabelFocused(context)
        : AppColors.getTextFieldBorderAndLabel(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppDimens.padding8.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (labelText != null) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.padding5.r),
              child: Text(
                labelText!,
                style: TextStyle(
                  fontSize: AppDimens.labelLarge,
                  fontWeight: FontWeight.w700,
                  color: borderLabelColor,
                  letterSpacing: 0.3,
                  fontFamily: LocaleCubit.currentLangCode == AppStrings.en
                      ? AppStrings.fontFamilyEn
                      : AppStrings.fontFamilyAr,
                ),
              ),
            ),
            SizedBox(height: AppDimens.sizedBox8.r),
          ],
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            textInputAction: textInputAction,
            keyboardType: keyboardType,
            textAlign: textAlign,
            inputFormatters: inputFormatters,
            style: style ??
                TextStyle(
                  fontSize: AppDimens.titleLarge,
                  fontWeight: FontWeight.w600,
                  color: Theme
                      .of(context)
                      .colorScheme
                      .onSurface,
                  fontFamily: LocaleCubit.currentLangCode == AppStrings.en
                      ? AppStrings.fontFamilyEn
                      : AppStrings.fontFamilyAr,
                ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                fontSize: AppDimens.bodyLarge,
                color: AppColors.getHintColor(context),
                fontWeight: FontWeight.w500,
                fontFamily: LocaleCubit.currentLangCode == AppStrings.en
                    ? AppStrings.fontFamilyEn
                    : AppStrings.fontFamilyAr,
              ),
              filled: true,
              fillColor: AppColors.getTextFieldFill(context),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppDimens.padding20.r,
                vertical: AppDimens.padding15.r,
              ),
              errorText: validationItem?.error,
              errorStyle: TextStyle(
                color: AppColors.getErrorColor(context),
                fontSize: AppDimens.bodySmall,
                fontWeight: FontWeight.w600,
                fontFamily: LocaleCubit.currentLangCode == AppStrings.en
                    ? AppStrings.fontFamilyEn
                    : AppStrings.fontFamilyAr,
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: hasError
                      ? AppColors.getErrorColor(context)
                      : AppColors.getTextFieldBorderAndLabel(context),
                  width: 1.2,
                ),
                borderRadius: BorderRadius.circular(AppDimens.borderRadius15.r),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: hasError
                      ? AppColors.getErrorColor(context)
                      : AppColors.getTextFieldBorderAndLabelFocused(context),
                  width: 2.0,
                ),
                borderRadius: BorderRadius.circular(AppDimens.borderRadius15.r),
              ),
              errorBorder: AppInputBorders.getErrorBorder(context).copyWith(
                borderRadius: BorderRadius.circular(AppDimens.borderRadius15.r),
              ),
              focusedErrorBorder:
              AppInputBorders.getErrorBorder(context).copyWith(
                borderRadius: BorderRadius.circular(AppDimens.borderRadius15.r),
              ),
              disabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.getTextFieldBorderAndLabel(context),
                  width: 1.0,
                ),
                borderRadius: BorderRadius.circular(AppDimens.borderRadius15.r),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.borderRadius15.r),
              ),
            ),
            onChanged: (String? value) => validateItemForm?.call(value),
            onFieldSubmitted: onFieldSubmitted,
            onEditingComplete: onEditingComplete,
            validator: validator,
          ),
        ],
      ),
    );
  }

  static void requestFocus(BuildContext context,
      FocusNode? requestedFocusNode) =>
      FocusScope.of(context).requestFocus(requestedFocusNode);
}
