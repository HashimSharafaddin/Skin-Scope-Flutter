import 'package:another_flushbar/flushbar.dart';
import 'package:skin_scope/config/constants.dart';
import 'package:skin_scope/presentation/sharedWidgets/progress_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:intl/intl.dart' as intl;
import 'dart:io';

import '../config/colors.dart';


showProgressDialog(BuildContext  context, String title){
  showDialog(context: context,
      barrierDismissible: false,
      useSafeArea: true,
      builder: (context) {return ProgressDialog(title: title);});
}



class AppMethods {

  static String resolveMediaImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    final t = path.trim();
    final embedded = RegExp(r'https?://[^\s]+').firstMatch(t);
    if (embedded != null) {
      return embedded.group(0)!;
    }
    if (t.startsWith('http://') || t.startsWith('https://')) return t;
    if (t.startsWith('/media/')) {
      final base = AppConstants.baseURL.replaceAll(RegExp(r'/+$'), '');
      return '$base$t';
    }
    // Paths stored relative to MEDIA_ROOT: userImages/… or uploads/…
    if (t.startsWith('userImages/') ||
        t.startsWith('uploads/') ||
        t.contains('/userImages/')) {
      final rel = t.startsWith('/') ? t.substring(1) : t;
      final base = AppConstants.baseURL.replaceAll(RegExp(r'/+$'), '');
      return '$base/media/$rel';
    }
    return '${AppConstants.imageDirURL}$t';
  }


  static void showMySnackBar(BuildContext context, Text text) {

    if(Platform.isAndroid){
      showCustomSnackBar(context, text);
    }

    else if(Platform.isIOS){
      showCustomFluchbar(context, text.data!);
    }

  }


  static void showCustomSnackBar(BuildContext context, Text text) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final scaffold = ScaffoldMessenger.of(context);
    scaffold.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        duration: const Duration(seconds: 3),
        dismissDirection: DismissDirection.horizontal,
        showCloseIcon: true,
        closeIconColor: Colors.yellowAccent,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        content: text,
      ),
    );
  }


  static showCustomFluchbar(BuildContext context, String message) {
    Flushbar(
      message: message,
      icon: const Icon(Icons.error, size: 28.0, color: Colors.redAccent),
      margin: const EdgeInsets.all(6.0),
      flushbarStyle: FlushbarStyle.FLOATING,
      flushbarPosition: FlushbarPosition.TOP,
      textDirection: Directionality.of(context),
      borderRadius: BorderRadius.circular(12),
      duration: const Duration(seconds: 3),
      leftBarIndicatorColor: colorPrimary,
    ).show(context);
  }

  /// Formats a DateTime to a readable date string
  /// Returns formatted date like "Dec 19, 2025" or "19 ديسمبر 2025" based on locale
  static String formatArticleDate(DateTime? date, BuildContext context) {
    if (date == null) return '';
    
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';
    
    if (isArabic) {
      return intl.DateFormat('dd MMMM yyyy', 'ar').format(date);
    } else {
      return intl.DateFormat('MMM dd, yyyy', 'en').format(date);
    }
  }

  /// Formats a DateTime to a short readable date string
  /// Returns formatted date like "Dec 19" or "19 ديسمبر"
  static String formatShortDate(DateTime? date, BuildContext context) {
    if (date == null) return '';
    
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';
    
    if (isArabic) {
      return intl.DateFormat('dd MMM', 'ar').format(date);
    } else {
      return intl.DateFormat('MMM dd', 'en').format(date);
    }
  }

}
