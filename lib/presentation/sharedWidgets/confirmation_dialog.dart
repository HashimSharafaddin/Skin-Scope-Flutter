import 'package:skin_scope/config/app_dimensions.dart';
import 'package:skin_scope/config/strings.dart';
import 'package:skin_scope/config/theme/gen/assets.gen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:skin_scope/utils/common_themes.dart';

import 'app_texts.dart';

class ConfirmationDialog extends StatelessWidget {

  IconData icon;
  Color? iconColor;
  Color? confirmButtonColor;
  final String title;
  final String hint;
  final String? confirmText;

  VoidCallback? onCancelClick;
  VoidCallback onConfirmClick;

   ConfirmationDialog({super.key,
     required this.title,
     required this.hint,
     required this.icon,
     required this.onConfirmClick,
     this.confirmText,
     this.iconColor = Colors.white,
     this.confirmButtonColor = Colors.red,
     this.onCancelClick
   });


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Warning Icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: iconColor?.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            SizedBox(height: 20),

            // Title
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),

            // Message
            Text(
              hint,
              style: cairoRegular.copyWith(fontSize: 14, color: Colors.grey.shade700, height: 1.5,),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 28),

            // Action Buttons
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      Strings.cancel.tr(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),

                // Confirm/Logout Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      onConfirmClick();
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: confirmButtonColor ?? Colors.red.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      confirmText ?? Strings.confirm.tr(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _onWillPop() {
    return Future.value(false);
  }
}
