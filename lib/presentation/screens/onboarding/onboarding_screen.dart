import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../config/colors.dart';
import '../../../config/app_dimensions.dart';
import 'dart:ui' as ui;

import '../../../config/strings.dart';
import '../../../config/theme/gen/assets.gen.dart';
import '../../../routes/app_router.dart';
import '../../../utils/common_themes.dart';
import '../../../utils/shared_prefrences_helper.dart';

import 'onboarding_widget_one.dart';
import 'onboarding_widget_three.dart';
import 'onboarding_widget_two.dart';

import '../../../injection_container.dart' as di;



@RoutePage()
class OnboardingScreen extends StatefulWidget {
  OnboardingScreen({Key? key}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();

}

class _OnboardingScreenState extends State<OnboardingScreen> {


  int selectedIndex =0;

  String buttonLabel = Strings.next.tr();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container (
            width: double.infinity,
            decoration:  BoxDecoration(gradient:   getScreenGradient()),
            child: getCurrentOnBoardingWidget()
      ),
    );
  }





  Widget getCurrentOnBoardingWidget(){


    return


      Stack(
        
        children: [



          AnimatedOpacity(
              opacity: selectedIndex==2?1.0:00,
              duration: Duration(milliseconds: 500),
              child: OnBoardingWidgetThree(),
          ),


          AnimatedOpacity(
            opacity: selectedIndex==1?1.0:00,
            duration: Duration(milliseconds: 500),
            child: OnBoardingWidgetTwo(),
          ),



          AnimatedOpacity(
            opacity: selectedIndex==0?1.0:00,
            duration: Duration(milliseconds: 500),
            child: OnBoardingWidgetOne(),
          ),










          Positioned.directional(
                textDirection: ui.TextDirection.rtl,
                bottom: Dimensions.getHeight(context, 5),
                end: 0, start: 0,

                  child:
                  Column(
                    children: [
                      _indicators(),
                      SizedBox(height: Dimensions.getHeight(context, 2),),

                        ElevatedButton.icon(
                            onPressed: () {

                              if(selectedIndex==2){
                                SharedPreferences prefs = di.locator();
                                prefs.setBool(isFirstOpenPref, false);
                                context.pushRoute(const LoginRoute());
                              }
                              else {
                                if(selectedIndex==1) buttonLabel = Strings.ok.tr();
                                setState(() { selectedIndex ++;});

                              }

                            },

                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 40),
                              backgroundColor:  colorPrimaryButton,
                              foregroundColor: Colors.white,

                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                              elevation: 2,
                            ),
                            label: Text(buttonLabel, style: cairoMedium.copyWith(color: Colors.white, fontSize: 16)),
                            icon:
                            selectedIndex == 2 ?
                            Icon(Icons.check, size: 25, color: Colors.white):
                            Icon(Icons.navigate_next_rounded, size: 25, color: Colors.white)

                        ),
                    ],
                  )
          ),
        ],
      );
  }



  _indicators(){

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          buildIndicator(selectedIndex==0),
          buildIndicator(selectedIndex==1),
          buildIndicator(selectedIndex==2),
        ],

      ),
    );

  }




  Widget buildIndicator (bool isSelected){
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        height: 12 ,
        width: isSelected ?40 :20,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          color: isSelected ? colorPrimaryButton : colorPrimaryButton.withOpacity(0.2),
        ),
      ),
    );
  }





}
