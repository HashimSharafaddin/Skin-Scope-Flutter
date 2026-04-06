import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skin_scope/config/constants.dart';
import 'package:skin_scope/utils/common_themes.dart';
import 'colors.dart';
class AppTheme {

  static ThemeData themeData(BuildContext context) {

    return ThemeData(
      useMaterial3: false,
      primaryColor: colorPrimary,
      focusColor: colorPrimary,
      dividerColor: Colors.transparent,
      fontFamily: AppConstants.fontFamily,
      cardTheme:
      CardThemeData( surfaceTintColor: Colors.white),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: colorPrimary,
        selectionHandleColor: colorPrimary,
      ),
      scaffoldBackgroundColor: Color(0xFFF5F2DA),

      appBarTheme:  AppBarTheme(
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          centerTitle: true,
          // backgroundColor: statusBarColor,
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black54),
          titleTextStyle: cairoMedium.copyWith(fontSize: 18, color: Colors.black87)
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      colorScheme: ThemeData().colorScheme.copyWith(

        primary: colorPrimary,
        secondary: colorAccent,
        brightness: Brightness.light,
      ),

      buttonTheme: Theme.of(context).buttonTheme.copyWith(colorScheme: const ColorScheme.light()),
    );
  }
}
