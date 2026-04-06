import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../config/app_dimensions.dart';
import '../config/constants.dart';

List<BoxShadow> getShadow(Color color) {
  return [
    BoxShadow(
      blurStyle: BlurStyle.normal,
      color: color.withOpacity(0.5),
      offset: const Offset(0, 5),
      blurRadius: 5,
      spreadRadius: 1,
    ),
  ];
}

List<BoxShadow> getCardShadow() {
  return [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 8,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),
  ];
}

List<BoxShadow> getElevatedCardShadow() {
  return [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 12,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];
}



LinearGradient getScreenGradient() {
  return
    LinearGradient(
      colors: [

        // Color(0xFFE9E8FC),
        Color(0xFFF7F5F0),
        Color(0xFFFFF6F2),
        Color(0xFFF5E5DA),
        Color(0xFFF5F2DA),
        Color(0xFFF5F2DA),

        // Color(0xFFFAFFFF),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
}


LinearGradient getMedicalMintGradient() {
  return LinearGradient(
    colors: [
      Color(0xFFF5FAFA), // Mint-white
      Color(0xFFF0F8F5), // Soft mint
      Color(0xFFEBF5F0), // Light teal-mint
      Color(0xFFE8F4F1), // Deeper mint
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}


LinearGradient getWarmGradient() {
  return LinearGradient(
    colors: [
      Color(0xFFF7F5F0), // Warm beige
      Color(0xFFFFF6F2), // Peachy pink
      Color(0xFFF5E5DA), // Peachy beige
      Color(0xFFF5F2DA), // Yellow-beige
      Color(0xFFF5F2DA), // Yellow-beige (duplicate)
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}


LinearGradient getCleanWhiteGradient() {
  return LinearGradient(
    colors: [
      Color(0xFFFFFFFF), // Pure white
      Color(0xFFFAFAFA), // Off-white
      Color(0xFFF5F5F5), // Very light gray
      Color(0xFFF0F0F0), // Light gray
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}



List<BoxShadow> getBottomNavShadow() {
  return [
    BoxShadow(
      color: Colors.grey.withOpacity(0.2),
      blurRadius: 5,
      spreadRadius: 1.5,
      offset: Offset(5, 0), // changes position of shadow
    ),
  ];
}



final cairoRegular = TextStyle(
  fontFamily: AppConstants.fontFamily,
  fontWeight: FontWeight.w400,
  fontSize: 14,
);

final cairoMedium = TextStyle(
  fontFamily: AppConstants.fontFamily,
  fontWeight: FontWeight.w500,
  fontSize: 14,
);

final cairoBold = TextStyle(
  fontFamily: AppConstants.fontFamily,
  fontWeight: FontWeight.w700,
  fontSize: 14,
);

final cairoBlack = TextStyle(
  fontFamily: AppConstants.fontFamily,
  fontWeight: FontWeight.w900,
  fontSize: 14,
);
