import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/config/app_dimensions.dart';
import 'package:skin_scope/routes/app_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/colors.dart';
import '../../../../config/strings.dart';
import '../../../../utils/app_methods.dart';
import '../../../../utils/common_themes.dart';
import '../../../../utils/shared_prefrences_helper.dart';
import '../../../sharedWidgets/app_logo_horizontal.dart';
import '../../../sharedWidgets/app_texts.dart';
import '../../../sharedWidgets/custom_input_widget.dart';
import '../../../sharedWidgets/main_button.dart';
import '../bloc/auth_bloc.dart';


@RoutePage()
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});


  @override
  RegisterScreenState createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> with SingleTickerProviderStateMixin {

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

   final _formKey = GlobalKey<FormState>();
   var uNameTextCtrl = TextEditingController();
   var emailTextCtrl = TextEditingController();
   var ageTextCtrl = TextEditingController();
   var uPasswordTextCtrl = TextEditingController();
   var uPasswordConfirmTextCtrl = TextEditingController();



   @override
  void initState()  {
    super.initState();
    
  }



  @override
  Widget build(BuildContext context) {

    return  Scaffold(


        backgroundColor: Colors.transparent,
        body:


         LayoutBuilder(builder: (context, constraints) {
           return

             Container (
               width: double.infinity,
               decoration:  BoxDecoration(gradient: getScreenGradient()),
                 child :
                 Stack(

                 children: [



                   SafeArea(
                     child: Container(
                         alignment: Alignment.center,
                         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                         width: double.infinity,
                         child: _pageBody()
                     ),
                   ),
                 ],
               
           )
             );
         })
    );
  }



   _pageBody(){
     return
       BlocConsumer<AuthBloc , AuthState>(
         listener: (context, scrnState) async {
           if (scrnState is AuthLoading) {
             if(scrnState.isLoading){
               showProgressDialog(context,Strings.register.tr());
             }
             else Navigator.pop(context);
             }


           if (scrnState is UserAuthenticationError) {
             Navigator.pop(context);
             AppMethods.showMySnackBar(context, Text(scrnState.error));
           }

           if (scrnState is UserRegisteredSuccessful) {
             Navigator.pop(context);
             saveUser(scrnState.userModel);

             //save user
             context.pushRoute(MainRoute());
           }

         },
         builder: (context, state) {


           return
             Column(
               crossAxisAlignment: CrossAxisAlignment.center,
               mainAxisAlignment: MainAxisAlignment.start,
               mainAxisSize: MainAxisSize.max,
               children: [


                 Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     crossAxisAlignment: CrossAxisAlignment.center,
                     children: [


                       SizedBox(height: Dimensions.getHeight(context, 2),),

                       AppLogoHorizontal(),
                       // SizedBox(height: Dimensions.getHeight(context, 3),),
                       // Center(child: AppText(text: Strings.register.tr()  , size: 35, color: Colors.black,)),
                     ]),

                 // Flexible(flex: 1, child: Container()),



                 Flexible(flex: 10,
                   child:
                   ListView(
                       shrinkWrap: true,
                       children: [
                         _credentialsFields(),
                       ]
                   ),
                 ),

                 Flexible(flex: 1, child: footerWidget()),

                 // footerWidget(),

                 const SizedBox(height: 5,),

               ],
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
               crossAxisAlignment: CrossAxisAlignment.center,
               children: [

                 SizedBox(height: Dimensions.getHeight(context, 2),),

                 Center(child: AppText(text: Strings.register.tr()  , size: 30, color: Colors.black,)),

                 SizedBox(height: Dimensions.getHeight(context, 1),),

                 CustomInputWidget(
                     kController: uNameTextCtrl,
                     hintText: Strings.name.tr(),
                     prefixIcon: Icon(Icons.person, color: colorGrey,),
                     action: TextInputAction.next,
                     validator: (value) {
                       if (value == null || value.isEmpty || value.length < 2) return Strings.enterValue.tr();
                       return null;
                     },
                     onSaved: (newValue) {}
                 ),

                 const SizedBox(height: 15),

                 CustomInputWidget(
                     kController: emailTextCtrl,
                     hintText: Strings.email.tr(),
                     action: TextInputAction.next,
                     keyboardType: TextInputType.emailAddress,
                     prefixIcon: Icon(Icons.mail, color: colorGrey,),
                     validator: (value) {
                       if (value == null || value.isEmpty) return Strings.enterValue.tr();
                       if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value)) return Strings.enterValue.tr();
                       return null;
                     }),

                 const SizedBox(height: 15),


                 CustomInputWidget(
                     kController: ageTextCtrl,
                     action: TextInputAction.next,
                     hintText: Strings.age.tr(),
                     prefixIcon: Icon(CupertinoIcons.calendar_today, color: colorGrey,),
                     validator: (value) {
                       if (value == null || value.isEmpty) return  Strings.enterValue.tr();
                       return null;
                     },
                     keyboardType: TextInputType.number
                 ),


                 const SizedBox(height: 15),


                 CustomInputWidget(
                     kController: uPasswordTextCtrl,
                     obscureText: _obscurePassword,
                     endIcon: IconButton(
                       visualDensity: VisualDensity.compact,
                       icon: Icon(
                         _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                         color: colorGrey,
                       ),
                       onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                     ),
                     prefixIcon: const Icon(Icons.lock, color: colorGrey,),
                     hintText: Strings.password.tr(),
                     validator: (value) {
                       if (value == null || value.isEmpty) return Strings.enterValue.tr();
                       if (value.length<8) return Strings.passwordLengthMsg.tr();
                       return null;
                     }),

                 const SizedBox(height: 15),


                 CustomInputWidget(
                     kController: uPasswordConfirmTextCtrl,


                     obscureText: _obscureConfirmPassword,
                     endIcon: IconButton(
                       visualDensity: VisualDensity.compact,
                       icon: Icon(
                         _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                         color: colorGrey,
                       ),
                       onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                     ),

                     prefixIcon: const Icon(Icons.lock, color: colorGrey,),
                     hintText: Strings.confirm_password.tr(),
                     validator: (value) {
                       var password = uPasswordTextCtrl.text;
                       if (value == null || value.isEmpty) return Strings.enterValue.tr();
                       if (value.length<8) return Strings.passwordLengthMsg.tr();
                       if (value != password) return Strings.confirm_password_does_not_matched.tr();
                       return null;
                     }
                     ),

                 const SizedBox(height: 20),


                 MainButton(
                     color: colorPrimaryButton,
                     text: Strings.send.tr(),
                     onTap: () {

                       if (_formKey.currentState!.validate()) {
                         if (uPasswordTextCtrl.text != uPasswordConfirmTextCtrl.text) {
                           AppMethods.showMySnackBar(context, Text(Strings.confirm_password_does_not_matched.tr()));
                           return;
                         }
                         FocusManager.instance.primaryFocus?.unfocus();
                         BlocProvider.of<AuthBloc>(context).add(
                             RegisterNewUserEvent(
                                 name: uNameTextCtrl.text.trim(),
                                 email: emailTextCtrl.text.trim(),
                                 age: ageTextCtrl.text.trim(),
                                 gender: '',
                                 skinType: '',
                                 password: uPasswordTextCtrl.text,
                             )
                         );
                       }

                     }
                 ),





               ]
           ),
         ),
       );

   }


   bool isValidFullName(String? fullName) {
     if (fullName== null) return false;
     if (fullName.isEmpty) return false;
     if (fullName.length < 3) return false;
     if (!fullName.contains(' ')) return false;


     // Regular expression to match alphabetic characters, spaces, hyphens, apostrophes, and periods
     final nameRegex = RegExp(r"^[a-zA-Z\s\-'.]+$");
     if (!nameRegex.hasMatch(fullName)) return false;
     // Check for consecutive spaces
     if (fullName.contains('  ')) return false;
     return true;
   }





   footerWidget(){
     return
       Container(
           padding: EdgeInsets.all(5),
           margin: EdgeInsets.symmetric(vertical: 5,horizontal: 8),
           child:
           Row(
             mainAxisAlignment: MainAxisAlignment.center,
             crossAxisAlignment: CrossAxisAlignment.center,
             children: [
               AppText(text: Strings.loginLbl.tr(), size: 16, color: Colors.black54 ),
               SizedBox(width: 5,),

               InkWell(child: AppText(text: Strings.login.tr(), size: 18, color: colorPrimaryButton, ),
                 onTap: () {
                 context.pushRoute(LoginRoute());
                 },
               ),

             ],
           )

       );
   }





}
