import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/config/app_dimensions.dart';
import 'package:skin_scope/config/strings.dart';
import 'package:skin_scope/presentation/screens/newDiagnose/bloc/diagnose_bloc.dart';
import 'package:skin_scope/presentation/sharedWidgets/app_texts.dart';
import 'package:skin_scope/presentation/sharedWidgets/main_button.dart';
import 'package:skin_scope/routes/app_router.dart';
import 'package:skin_scope/utils/app_methods.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../config/colors.dart';
import '../../../../utils/common_themes.dart';


@RoutePage()
class DiagnoseScreen extends StatefulWidget {
  const DiagnoseScreen({super.key});
  @override
  DiagnoseScreenState createState() => DiagnoseScreenState();
}

class DiagnoseScreenState extends State<DiagnoseScreen> with SingleTickerProviderStateMixin {

  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
          appBar: AppBar(
            backgroundColor: statusBarColor,
            title: Text(context.tr(Strings.diagnosis)),),
          body:
          SafeArea(
              child:
              Stack(
                alignment: Alignment.center,
                children: [


                  Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      decoration:  BoxDecoration(gradient: getScreenGradient()),
                      width: double.infinity,
                      child: _pageBody()
                  ),
                ],
              )
        )
      );
  }

  _pageBody(){
    return
      BlocConsumer<DiagnoseBloc , DiagnoseState>(
        listener: (context, uploadState) async {


          if (uploadState is DiagnoseScreenStarted) {
            setState(() {
              _image=null;
              selectedImage=null;
            });
          }

          if (uploadState is IsDataLoading) {

            if(uploadState.isLoading){
              showProgressDialog(context, Strings.send.tr());
            }
            else {
              Navigator.pop(context);
            }
          }


          if (uploadState is IsProcessError) {
            Navigator.pop(context);
            AppMethods.showMySnackBar(context, Text(uploadState.error));
          }

          if (uploadState is ProcessSuccess) {
            Navigator.pop(context);
            context.pushRoute(DiagnoseResultRoute(resultModel: uploadState.processingResult));
          }

        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 5),
                _attachmentWidget(),
              ],
            ),
          );
        },
      );



  }






   Widget _attachmentWidget(){
     return Column(
       crossAxisAlignment: CrossAxisAlignment.center,
       mainAxisAlignment: MainAxisAlignment.center,
       children: [
           // Enhanced Instruction Card
           Container(
             decoration: BoxDecoration(
               color: Colors.white,
               borderRadius: BorderRadius.circular(20),
               boxShadow: [
                 BoxShadow(
                   color: Colors.black.withOpacity(0.08),
                   blurRadius: 12,
                   offset: Offset(0, 4),
                 ),
               ],
             ),
             padding: EdgeInsets.all(20),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.center,
               mainAxisAlignment: MainAxisAlignment.center,
               children: [

                 Text(Strings.choose_skin_image.tr(), style: cairoMedium.copyWith(fontSize: 16, color: Colors.black87,), textAlign: TextAlign.center),
                 SizedBox(height: 15),


                 // Camera Button

                 Container(
                   width: 80, height: 80,
                   decoration: BoxDecoration(
                     gradient: const LinearGradient(
                       colors: [colorPrimary, colorPrimaryDark, colorPinkDark],
                       begin: Alignment.topLeft,
                       end: Alignment.bottomRight,
                     ),
                     borderRadius: BorderRadius.circular(16),
                     boxShadow: [
                       BoxShadow(
                         color: colorPrimary.withOpacity(0.4),
                         blurRadius: 12,
                         offset: Offset(0, 4),
                       ),
                     ],
                   ),
                   child: Material(
                     color: Colors.transparent,
                     child: InkWell(
                       borderRadius: BorderRadius.circular(16),
                       onTap: _showChoseImageDialog,
                       child: const Icon(
                         Icons.photo_camera_back_rounded,
                         size: 45,
                         color: Colors.white,
                       ),
                     ),
                   ),
                 ),
               ],
             ),
           ),

           SizedBox(height: 15),

           // Enhanced Image Preview
           if (_image != null) ...[
             Container(
               margin: EdgeInsets.symmetric(horizontal: 10),
               decoration: BoxDecoration(
                 color: Colors.white,
                 borderRadius: BorderRadius.circular(16),
                 boxShadow: [
                   BoxShadow(
                     color: Colors.black.withOpacity(0.08),
                     blurRadius: 12,
                     offset: Offset(0, 4),
                   ),
                 ],
               ),
               child: Column(
                 children: [
                   Padding(
                     padding: EdgeInsets.all(8),
                     child: ClipRRect(
                       borderRadius: BorderRadius.circular(12),
                       child: Image.file(
                         _image!,
                         fit: BoxFit.cover,
                         width: double.infinity,
                         height: Dimensions.getHeight(context, 40),
                       ),
                     ),
                   ),


                   Padding(
                     padding: EdgeInsets.symmetric(horizontal: 6).copyWith(top: 10),
                     child: Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       crossAxisAlignment: CrossAxisAlignment.center,
                       children: [

                         // send button
                         Expanded(
                           child: ElevatedButton.icon(
                             onPressed: () {
                               var fileName = selectedImage!.path.split('/').last;
                               BlocProvider.of<DiagnoseBloc>(context).add(StartDiagnoseEvent(file: selectedImage!, fileName: fileName),);
                             },
                             style: ElevatedButton.styleFrom(
                               padding: EdgeInsets.symmetric(vertical: 14),
                               backgroundColor:  colorPrimaryButton,
                               foregroundColor: Colors.white,
                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                               elevation: 2,
                             ),
                               label: Text(Strings.send.tr(), style: cairoMedium.copyWith(color: Colors.white, fontSize: 14)),
                               icon: Icon(Icons.upload_outlined, size: 18, color: Colors.white)

                           ),
                         ),


                         SizedBox(width: 12),


                         // cancel button
                         Expanded(
                           child: ElevatedButton.icon(
                             onPressed: () {
                               setState(() {
                                 _image = null;
                                 selectedImage = null;
                               });
                             },
                             style: ElevatedButton.styleFrom(
                               padding: EdgeInsets.symmetric(vertical: 14),
                               backgroundColor:  Colors.white,
                               foregroundColor: Colors.black,
                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade300),),
                               elevation: 2,
                             ),
                             label:Text(Strings.cancel.tr(), style: cairoMedium.copyWith(color: Colors.red, fontSize: 14)),
                             icon: Icon(Icons.delete_outline, size: 18, color: Colors.red)
                           ),
                         ),

                       ],
                     ),
                   ),


                   const SizedBox(height: 15),


                 ],
               ),
             ),

           ],

           SizedBox(height: 20),
         ],
     );
   }


   File? _image;
   final picker = ImagePicker();
   File? selectedImage;

   //Image Picker function to get image from gallery
   Future getImageFromGallery() async {
     XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 60, );
     setState(() {
       if (image != null) {
         _image = File(image.path);
         selectedImage = _image;
         setState(() {});
       }
     });
   }

   //Image Picker function to get image from camera
   Future getImageFromCamera() async {
     XFile? image = await picker.pickImage(source: ImageSource.camera, );
     setState(() {
       if (image != null) {
         _image = File(image.path);
         selectedImage = _image;
         setState(() {});
       }
     });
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




}
