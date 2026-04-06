import 'package:skin_scope/config/colors.dart';
import 'package:skin_scope/presentation/sharedWidgets/app_logo_horizontal.dart';
import 'package:easy_localization/easy_localization.dart' as el ;

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:skin_scope/utils/common_themes.dart';

import '../../../config/app_dimensions.dart';
import '../../../config/strings.dart';
import '../../../config/theme/gen/assets.gen.dart';


class OnBoardingWidgetOne extends StatelessWidget {

   OnBoardingWidgetOne({ super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(

        children: [

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [

              

              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [


                  Container(
                    width: double.infinity,
                    height: Dimensions.getHeight(context, 50),
                    padding: EdgeInsets.all(30),
                    decoration:  BoxDecoration(
                      color: Color(0xFFFDA89D).withOpacity(0.6),
                      boxShadow: getShadow(Colors.grey.withOpacity(0.5)),
                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))
                    ),
                    child: Image.asset(ProjectAssets.img.introImg1.path, fit: BoxFit.contain,)
                  ),


                  SizedBox(height:  Dimensions.getHeight(context, 3)),


                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child:


                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [


                        Text(
                          Strings.onboardingTitle1.tr(),
                          textAlign: TextAlign.center,
                          style: cairoBold.copyWith(fontSize: 20),
                        ),



                        SizedBox(height:  Dimensions.getHeight(context, 3)),



                        Text(
                          Strings.onboardingBody1.tr(),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.black87, fontFamily: 'Tajawal'),
                        ),


                      ],
                    ),
                  ),



                  SizedBox(height:  Dimensions.getHeight(context, 20)),


                  // Container(
                  //   margin: EdgeInsets.symmetric(vertical: 25),
                  //   width: Dimensions.getWidth(context, 25),
                  //   child : Image.asset(ProjectAssets.img.logo.path),
                  // ),



                ],
              ),




            ],
          ),

        ],
      ),
    );
  }
}





