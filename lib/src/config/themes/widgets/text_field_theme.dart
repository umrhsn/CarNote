import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

class AppTextFieldThemes {
  static InputDecorationTheme inputDecorationTheme({required bool isLight}) {
    UnderlineInputBorder focusedBorder = UnderlineInputBorder(
      borderSide: BorderSide(
        color: isLight
            ? AppColors.textFieldFocusedLight
            : AppColors.textFieldFocusedDark,
        width: 2.0,
      ),
    );

    UnderlineInputBorder underlineInputBorderWithColorHint =
        UnderlineInputBorder(
      borderSide: BorderSide(
        color: isLight ? AppColors.hintLight : AppColors.hintDark,
        width: 0,
      ),
    );

    UnderlineInputBorder focusedErrorBorder = UnderlineInputBorder(
      borderSide: BorderSide(
        color: isLight ? AppColors.errorLight : AppColors.errorDark,
        width: 2.0,
      ),
    );

    UnderlineInputBorder errorBorder = UnderlineInputBorder(
      borderSide: BorderSide(
        color: isLight ? AppColors.errorLight : AppColors.errorDark,
        width: 1.5,
      ),
    );

    return InputDecorationTheme(
      filled: true,
      fillColor:
          isLight ? AppColors.textFieldFillLight : AppColors.textFieldFillDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      floatingLabelStyle: TextStyle(
        color: isLight ? AppColors.primaryLight : AppColors.primaryDark,
        fontWeight: FontWeight.w600,
      ),
      focusColor: isLight
          ? AppColors.textFieldFocusedLight
          : AppColors.textFieldFocusedDark,
      labelStyle: TextStyle(
        color: isLight ? AppColors.hintLight : AppColors.hintDark,
        fontWeight: FontWeight.w500,
      ),
      focusedBorder: focusedBorder,
      // enabledBorder: underlineInputBorderWithColorHint,
      disabledBorder: underlineInputBorderWithColorHint.copyWith(
        borderSide: BorderSide(
          color: isLight
              ? AppColors.hintLight.withValues(alpha: 0.3)
              : AppColors.hintDark.withValues(alpha: 0.3),
          width: 1.0,
        ),
      ),
      focusedErrorBorder: focusedErrorBorder,
      errorBorder: errorBorder,
      errorStyle: TextStyle(
        color: isLight ? AppColors.errorLight : AppColors.errorDark,
        fontWeight: FontWeight.w500,
      ),
      border: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(
          width: 0,
        ),
      ),
      hintStyle: TextStyle(
          fontWeight: FontWeight.normal,
          color: isLight
              ? AppColors.hintLight.withValues(alpha: 0.7)
              : AppColors.hintDark.withValues(alpha: 0.7)),
    );
  }
}
