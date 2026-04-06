import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skin_scope/config/app_dimensions.dart';
import 'package:skin_scope/domain/models/user.dart';
import 'package:skin_scope/presentation/screens/profile/widget/profile_button.dart';
import 'package:skin_scope/presentation/screens/auth/bloc/auth_bloc.dart';
import 'package:skin_scope/presentation/sharedWidgets/confirmation_dialog.dart';
import 'package:skin_scope/routes/app_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../config/colors.dart';
import '../../../../../config/strings.dart';
import '../../../../../utils/app_methods.dart';
import '../../../../../utils/shared_prefrences_helper.dart';
import '../../../../utils/common_themes.dart';
import '../../../sharedWidgets/app_texts.dart';


@RoutePage()
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  ProfileScreenState createState() => ProfileScreenState();
}
class ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {

  User? userData;
  @override
  void initState()  {
    super.initState();
    userData = getUser();
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
        appBar: AppBar(
          backgroundColor: statusBarColor,
          title: Text(context.tr(Strings.myAccount)),
        ),

        body:
        SafeArea(
            child:
            Stack(
              children: [
                Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    width: double.infinity,
                    decoration: BoxDecoration(gradient: getScreenGradient()),
                    child: _pageBody(context)
                ),
              ],
            )
        )
    );
  }


  _pageBody(BuildContext context){
    return
      BlocConsumer<AuthBloc , AuthState>(
        listener: (context, scrnState) async {
          if (scrnState is AuthLoading) {
            if (scrnState.isLoading) {
              showProgressDialog(context, Strings.send.tr());
            } else {
              Navigator.of(context, rootNavigator: true).maybePop();
            }
          }

          if (scrnState is UserAuthenticationError) {
            Navigator.of(context, rootNavigator: true).maybePop();
            AppMethods.showMySnackBar(context, Text(scrnState.error));
          }

          if (scrnState is UserRegisteredSuccessful) {
            Navigator.of(context, rootNavigator: true).maybePop();

            saveUser(scrnState.userModel);
            setState(() {
              userData = getUser();
            });
          }
        },
        builder: (context, state) {


          return
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [


                // Enhanced Profile Avatar
                GestureDetector(
                  onTap: _showChoseImageDialog,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _profileAvatar(),
                  ),
                ),

                SizedBox(height: 10,),

                if (userData != null) ...[
                  Text(
                    userData!.name ?? '',
                    style: cairoBold.copyWith(fontSize: 22, color: Colors.black87),
                  ),

                  SizedBox(height: 5,),

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.email_outlined, size: 14, color: Colors.grey.shade600),
                      SizedBox(width: 4),
                      Text(
                        userData!.email ?? '',
                        style: cairoMedium.copyWith(fontSize: 14, color: Colors.grey.shade700,),
                      ),
                    ],
                  ),
                  if ((userData!.age ?? '').isNotEmpty) ...[
                    SizedBox(height: 5),
                    Text(
                      '${Strings.age.tr()}: ${userData!.age}',
                      style: cairoMedium.copyWith(fontSize: 14, color: Colors.grey.shade700,),
                    ),
                  ],
                ],

                SizedBox(height: 10,),


                Flexible(
                  flex: 9,
                  child:
                  ListView(
                      shrinkWrap: true,
                      children: [

                        ProfileButtonWidget(
                            title: Strings.prev_diagnosis.tr(),
                            icon: Icon(Icons.history, color: Colors.black87 , size: 25,),
                            onTap: () {
                              context.pushRoute(const HistoryRoute());
                            }
                        ),

                        ProfileButtonWidget(
                            title: Strings.changePass.tr(),
                            icon: Icon(Icons.password_rounded, color: Colors.black87 , size: 25,),
                            onTap: () {
                              context.pushRoute(const EditProfileRoute());
                            }),


                        ProfileButtonWidget(
                            title: Strings.change_language.tr(),
                            icon: Icon(Icons.language, color: Colors.black87 , size: 25,),
                            onTap: () {
                              showLanguageChangeDialog(context);
                            }),

                        ProfileButtonWidget(
                            title: Strings.aboutApp.tr(),
                            icon: Icon(Icons.info_outline_rounded, color: Colors.black87 , size: 25,),
                            onTap: () {
                              context.pushRoute(const AboutRoute());
                            }),

                        ProfileButtonWidget(
                            title: Strings.privacyPolicy.tr(),
                            icon: Icon(Icons.privacy_tip_outlined, color: Colors.black87 , size: 25,),
                            onTap: () {
                              context.pushRoute(const PrivacyPolicyRoute());
                            }),


                        ProfileButtonWidget(
                            title: Strings.logOut.tr(),
                            icon: Icon(Icons.logout, color: Colors.redAccent , size: 25,),
                            onTap: () {
                              _showLogoutConfirmDialog();
                            }),

                      ]
                  ),
                ),

                const SizedBox(height: 2,),

              ],
            );
        },
      );

  }



  void showLanguageChangeDialog(BuildContext context) {
    SharedPreferences preferences = GetIt.instance();
    var isArabicLang = preferences.getBool(isArabic) ?? false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Row(
                  children: [
                    Icon(Icons.language, color: colorPrimaryDark, size: 24),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        Strings.change_language.tr(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                
                // English Option
                _buildLanguageOption(
                  context: context,
                  flag: '🇺🇸',
                  label: 'English',
                  isSelected: !isArabicLang,
                  onTap: () {
                    Navigator.of(context).pop();
                    preferences.setBool(isArabic, false);
                    context.setLocale(Locale('en', 'US'));
                    setState(() {});
                  },
                ),
                
                SizedBox(height: 12),
                
                // Arabic Option
                _buildLanguageOption(
                  context: context,
                  flag: '🇸🇦',
                  label: 'العربية',
                  isSelected: isArabicLang,
                  onTap: () {
                    Navigator.of(context).pop();
                    preferences.setBool(isArabic, true);
                    context.setLocale(Locale('ar', 'EG'));
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String flag,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? colorPrimary.withOpacity(0.3) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? colorPrimaryDark : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              // Flag emoji
              Text(
                flag,
                style: TextStyle(fontSize: 32),
              ),
              SizedBox(width: 16),
              
              // Label
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
              ),
              
              // Check icon
              if (isSelected)
                Icon(Icons.check_circle, color: Colors.green, size: 24)
              else
                Icon(Icons.radio_button_unchecked, color: Colors.grey.shade400, size: 24),
            ],
          ),
        ),
      ),
    );
  }


  Widget _profileAvatar() {
    final url = AppMethods.resolveMediaImageUrl(userData?.profileImage);
    final hasPhoto = url.isNotEmpty;
    return CircleAvatar(
      radius: 50,
      backgroundColor: Colors.grey.shade200,
      child: ClipOval(
        child: hasPhoto ?
        Image.network(
          url,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            CupertinoIcons.profile_circled,
            size: 70,
            color: Colors.indigo.shade700,
          ),
        ) :
        Icon(CupertinoIcons.profile_circled, size: 70, color: Colors.indigo.shade700,),
      ),
    );
  }

  // Future<void> _pickAndUploadProfileImage() async {
  //   final picker = ImagePicker();
  //   final xfile = await picker.pickImage(
  //     source: ImageSource.gallery,
  //     imageQuality: 85,
  //     maxWidth: 1600,
  //   );
  //   if (xfile == null || !mounted) return;
  //   final name = xfile.name.isNotEmpty ? xfile.name : 'profile.jpg';
  //   context.read<AuthBloc>().add(UploadProfileImageEvent(imagePath: xfile.path, fileName: name));
  // }




  File? _image;
  final picker = ImagePicker();
  File? selectedImage;

  //Image Picker function to get image from gallery
  Future getImageFromGallery() async {
    XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 60, );
    // setState(() {

      if (image == null || !mounted) return;
      _image = File(image.path);
      selectedImage = _image;
      final name = image.name.isNotEmpty ? image.name : 'profile.jpg';
      context.read<AuthBloc>().add(UploadProfileImageEvent(imagePath: image.path, fileName: name));
    // });
  }

  //Image Picker function to get image from camera
  Future getImageFromCamera() async {
    XFile? image = await picker.pickImage(source: ImageSource.camera, );

    if (image == null || !mounted) return;
    _image = File(image.path);
    selectedImage = _image;
    final name = image.name.isNotEmpty ? image.name : 'profile.jpg';
    context.read<AuthBloc>().add(UploadProfileImageEvent(imagePath: image.path, fileName: name));

  }






  _showChoseImageDialog(){
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Row(
                  children: [
                    Icon(Icons.add_photo_alternate, color: colorPrimaryDark, size: 24),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        Strings.choose_img_using.tr(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // Gallery Option
                _buildImageSourceOption(
                  context: context,
                  icon: Icons.photo_library_rounded,
                  title: 'from_gallery'.tr(),
                  iconColor: Colors.blue.shade600,
                  backgroundColor: Colors.blue.shade50,
                  onTap: () {
                    Navigator.of(context).pop();
                    getImageFromGallery();
                  },
                ),

                SizedBox(height: 12),

                // Camera Option
                _buildImageSourceOption(
                  context: context,
                  icon: Icons.camera_alt_rounded,
                  title: 'from_camera'.tr(),
                  iconColor: Colors.green.shade600,
                  backgroundColor: Colors.green.shade50,
                  onTap: () {
                    Navigator.of(context).pop();
                    getImageFromCamera();
                  },
                ),

                SizedBox(height: 20),

                // Cancel Button
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      Strings.cancel.tr(),
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageSourceOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: backgroundColor.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // Icon Container
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),

              // Text Content
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),

              // Arrow Icon
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }





  void _showLogoutConfirmDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return
          ConfirmationDialog(
            title: Strings.logOut.tr(),
            hint: Strings.logoutConfirmMsg.tr(),
            icon: Icons.logout_rounded,
            confirmText: Strings.confirm.tr(),
            iconColor: Colors.red.shade600,
            onConfirmClick: () {
              _logOut();
          },);
      },
    );
  }


  _logOut(){
    deleteExistUser();
    context.replaceRoute(LoginRoute());
  }




}
