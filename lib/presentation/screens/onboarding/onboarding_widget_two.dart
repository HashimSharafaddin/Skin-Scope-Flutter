import 'package:easy_localization/easy_localization.dart' as el;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import '../../../config/app_dimensions.dart';
import '../../../config/strings.dart';
import '../../../config/theme/gen/assets.gen.dart';
import '../../../utils/common_themes.dart';



class OnBoardingWidgetTwo extends StatelessWidget {



  const OnBoardingWidgetTwo({ super.key});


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
                      child: Image.asset(ProjectAssets.img.introImg2.path, fit: BoxFit.contain,)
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
                          Strings.onboardingTitle2.tr(),
                          textAlign: TextAlign.center,
                          style: cairoBold.copyWith(fontSize: 20, color: Colors.black),
                        ),



                        SizedBox(height:  Dimensions.getHeight(context, 3)),



                        Text(
                          Strings.onboardingBody2.tr(),
                          textAlign: TextAlign.center,
                          style: cairoMedium.copyWith(fontSize: 16, color: Colors.black54),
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



