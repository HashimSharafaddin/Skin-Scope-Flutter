class EndPoints {

  static const String register = "auth/register";
  static const String checkLogin = "auth/checkLogin";
  static const String editUserData = "auth/editUserData";
  static const String uploadProfileImage = "auth/uploadProfileImage";

  /// Matches Django `core/urls.py` → `path('diagnose/', include('diagnose.urls'))`
  static const String processImage = "diagnose/processImage";
  static const String getUploadsHistoryList = "diagnose/getUploadsHistoryList";
  static const String deleteHistoryItem = "diagnose/deleteHistoryItem";
  static const String setReportRating = "diagnose/setReportRating";
}
