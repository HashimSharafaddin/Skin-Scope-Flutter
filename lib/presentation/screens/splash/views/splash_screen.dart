import 'dart:async';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../../config/app_dimensions.dart';
import '../../../../../routes/app_router.dart';
import '../../../../config/theme/gen/assets.gen.dart';
import '../../../../utils/common_themes.dart';
import '../../../../utils/shared_prefrences_helper.dart';


@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});


  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {

  SharedPreferences prefs = GetIt.instance();

  @override
  void initState() {
    super.initState();

    var isUserLoggedIn = prefs.getBool(isUserLoggedInPref) ?? false;
    var isFirstOpen = prefs.getBool(isFirstOpenPref) ?? true;
    Timer(const Duration(seconds: 2), () {
      if(!mounted) return;
      if (isUserLoggedIn) {
        context.pushRoute(const MainRoute());
      }
      else {
        if(isFirstOpen) context.pushRoute(OnboardingRoute()); // onboarding
        else context.pushRoute(const LoginRoute());
      }
    });

  }


  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
          backgroundColor: Colors.transparent,
          body:
          Container (
              width: double.infinity,
              decoration:  BoxDecoration(gradient: getScreenGradient()),
              child: SafeArea(
                  child:
                  Stack(
                    children: [

                      Center(
                        child:
                        Container(
                          padding: EdgeInsets.all(5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [

                              Container(
                                width: Dimensions.getWidth(context, 40),
                                height: Dimensions.getWidth(context, 40),
                                child : Image.asset(ProjectAssets.img.logo.path),
                              ),

                            ],
                          ),

                        ),
                      )
                    ],
                  )
              )
          )
      );
  }
}
