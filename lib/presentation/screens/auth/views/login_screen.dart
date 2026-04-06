import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/presentation/screens/auth/bloc/auth_bloc.dart';
import 'package:skin_scope/presentation/sharedWidgets/app_logo_horizontal.dart';
import 'package:skin_scope/presentation/sharedWidgets/main_button.dart';
import 'package:skin_scope/routes/app_router.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';

import 'package:flutter/material.dart';

import 'package:flutter/widgets.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '../../../../config/app_dimensions.dart';
import '../../../../config/colors.dart';
import '../../../../config/strings.dart';

import '../../../../utils/app_methods.dart';
import '../../../../utils/common_themes.dart';
import '../../../sharedWidgets/app_texts.dart';
import '../../../sharedWidgets/custom_input_widget.dart';


@RoutePage()
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});


  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {

   SharedPreferences preferences = GetIt.instance();

  bool _obscurePassword = true;

  @override
  void initState()  {
    super.initState();
  }


   var uNameTextCtrl = TextEditingController();
   var uPasswordTextCtrl = TextEditingController();

   final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {

    return  Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.transparent,
        body:
        Container (
            width: double.infinity,
            decoration:  BoxDecoration(gradient: getScreenGradient()),
            child :Stack(
              alignment: Alignment.center,
              children: [


                  SafeArea(
                    child:
                    Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        width: double.infinity,
                        child: _pageBody()
                      ),
                      ),
                    ],



        )
        )
    );
  }


   _pageBody(){
     return
       BlocConsumer<AuthBloc , AuthState>(
         listener: (context, scrnState) async {
           if (scrnState is AuthLoading) {
             if(scrnState.isLoading) showProgressDialog(context,Strings.login.tr());
             else Navigator.pop(context);
           }


           if (scrnState is UserAuthenticationError) {
             Navigator.pop(context);
             AppMethods.showMySnackBar(context, Text(scrnState.error));
           }

           if (scrnState is UserLoginSuccessful) {
             Navigator.pop(context);
             saveUser(scrnState.userModel);  //save user
             context.pushRoute(const MainRoute());
           }

         },
         builder: (context, state) {


           return

             Column(
                 mainAxisAlignment: MainAxisAlignment.start,
                 mainAxisSize: MainAxisSize.max,
                 crossAxisAlignment: CrossAxisAlignment.center,
                 children: [



                     Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     crossAxisAlignment: CrossAxisAlignment.center,
                     children: [

                       SizedBox(height: Dimensions.getHeight(context, 2),),

                       AppLogoHorizontal(),


                     ]),


                   Flexible(flex: 1, child: Container()),



                   Expanded(
                     flex: 10,
                     child:
                     ListView(
                         shrinkWrap: true,
                         children: [ _credentialsFields() ]
                     ),
                   ),



                   Flexible(flex: 1, child: footerWidget()),


                   SizedBox(height: 5,)
                 ]
             );
         },
       );

   }



   _credentialsFields(){
     return
       Padding(
         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
         child: Form(
           key: _formKey,
           child: Column(
               mainAxisAlignment: MainAxisAlignment.center,
               mainAxisSize: MainAxisSize.min,
               crossAxisAlignment: CrossAxisAlignment.center,
               children: [



                 SizedBox(height: Dimensions.getHeight(context, 3),),

                 Center(child: AppText(text: Strings.login.tr(), size: 30, color: Colors.black,)),

                 SizedBox(height: Dimensions.getHeight(context, 3),),


                 CustomInputWidget(
                     kController: uNameTextCtrl,
                     keyboardType: TextInputType.emailAddress,
                     prefixIcon: const Icon(Icons.person, color: colorGrey,),
                     hintText: Strings.email.tr(),
                     // hintText: Strings.emailOrMobile,
                     validator: (value) {
                       if (value == null || value.isEmpty) return Strings.enterValue.tr();
                       return null;
                     },
                 ),

                 SizedBox(height: 15,),

                 CustomInputWidget(
                     kController: uPasswordTextCtrl,
                     obscureText: _obscurePassword,
                     prefixIcon: const Icon(Icons.lock, color: colorGrey,),
                     endIcon: IconButton(
                       visualDensity: VisualDensity.compact,
                       icon: Icon(
                         _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                         color: colorGrey,
                       ),
                       onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                     ),
                     hintText: Strings.password.tr(),
                     validator: (value) {
                       if (value == null || value.isEmpty) return Strings.enterValue.tr();
                       return null;
                     },
                 ),

                 const SizedBox(height: 30,),


                 MainButton(
                   color: colorPrimaryButton,
                   text: Strings.send.tr(),
                   onTap: () {
                     if(_formKey.currentState!.validate()){
                       BlocProvider.of<AuthBloc>(context).add(LoginUserEvent(email: uNameTextCtrl.text, password: uPasswordTextCtrl.text));
                     }
                   }
                 ),



               ]
           ),
         ),
       );

   }



   footerWidget(){
     return
       Container(
           margin: const EdgeInsets.symmetric(vertical: 15,horizontal: 8),
           child:

           Row(
             mainAxisAlignment: MainAxisAlignment.center,
             crossAxisAlignment: CrossAxisAlignment.center,
             children: [
               AppText(text: Strings.registerLbl.tr(), size: 16, color: Colors.black54 ),
               const SizedBox(width: 5,),
               InkWell(child: AppText(text: Strings.register.tr(), size: 18, color: colorPrimaryButton ),
                 onTap: () {
                   context.pushRoute(const RegisterRoute());
                 },
               ),
             ],
           )
       );
   }


}
