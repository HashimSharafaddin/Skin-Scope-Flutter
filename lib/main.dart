import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';
import 'config/app/skin_check_app.dart';
import 'injection_container.dart' as di;


void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await di.init();

  SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
          statusBarColor: Color(0xFFF7F5F0),
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.dark));

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  var lngId = await getLangId();
  var defaultLocale = lngId == 1 ? Locale('ar', 'EG') : Locale('en', 'US');

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en', 'US'), Locale('ar', 'EG')],
      startLocale: defaultLocale ,
      path: 'assets/translations', // Path to your JSON files
      fallbackLocale:  defaultLocale,
      child: const SkinScopeApp(),
    ),
  );

}