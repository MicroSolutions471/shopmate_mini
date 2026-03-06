// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:shop_mate/core/constants/app_colors.dart';

Widget datePickerTheme(BuildContext context, Widget? child) {
  return Theme(
    data: Theme.of(context).copyWith(
      timePickerTheme: TimePickerThemeData(
        dayPeriodColor: AppColors.primary,

        dialBackgroundColor: AppColors.primary.withValues(alpha: 0.1),
        dayPeriodShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        dayPeriodBorderSide: const BorderSide(),
        shape: const RoundedRectangleBorder(),
      ),
      datePickerTheme: DatePickerThemeData(
        dividerColor: Colors.transparent,
        headerBackgroundColor: AppColors.primary,
        headerForegroundColor: Colors.white,
        shape: const RoundedRectangleBorder(),
      ),

      colorScheme: Theme.of(context).colorScheme.copyWith(
        primary: AppColors.primary,
        onPrimary: Colors.white,
      ),
    ),
    child: child!,
  );
}
