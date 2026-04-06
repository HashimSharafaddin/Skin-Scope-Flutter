import 'package:skin_scope/config/app_dimensions.dart';
import 'package:skin_scope/config/strings.dart';
import 'package:skin_scope/config/theme/gen/assets.gen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_texts.dart';

class ProgressDialog extends StatelessWidget {
  final String title;

   ProgressDialog({super.key, required this.title});


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return WillPopScope(
      onWillPop: () {
        return Future.value(false);
      },
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 55.0, vertical: 30.0),
        alignment: AlignmentDirectional.center,
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                  margin: EdgeInsets.all(5),
                  padding: EdgeInsets.all(8),
                  width: Dimensions.getWidth(context, 20),
                  height: Dimensions.getWidth(context, 20),
                  child:

                  Image.asset(ProjectAssets.img.loading.path)
                  // const CircularProgressIndicator()

              ),
              // Container(
              //     width: double.infinity,
              //     alignment: AlignmentDirectional.center,
              //     margin: EdgeInsets.all(5),
              //     padding: EdgeInsets.all(8),
              //     child: AppText(
              //       size: 20,
              //       text: title,
              //       color: Colors.black87,
              //       isBold: true,
              //     )),
              Container(
                  width: double.infinity,
                  alignment: AlignmentDirectional.center,
                  padding: EdgeInsets.all(8),
                  child: AppText(
                      size: 16,
                      text: Strings.please_wait.tr(),
                      color: Colors.black)),
              const SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _onWillPop() {
    return Future.value(false);
  }
}
