import 'package:skin_scope/domain/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../injection_container.dart' as di;




const String isArabic = 'isArabic';
const String isFirstOpenPref = 'isFirstOpenPref';
const String isUserLoggedInPref = 'isUserLoggedInPref';


const String userEmailPref = 'userEmailPref';
const String userIDPref = 'userIDPref';
const String userNamePref = 'userNamePref';
const String userAgePref = 'userAgePref';
const String authTokenPref = 'authTokenPref';
const String userProfileImagePref = 'userProfileImagePref';



Future<int> getLangId() async {
  SharedPreferences prefs = di.locator();
  bool isAr =  prefs.getBool(isArabic) ?? true;
  return isAr ? 1 : 2;
}





saveUser(User model) {
  SharedPreferences prefs = di.locator();
  final previousToken = prefs.getString(authTokenPref);
  final previousProfileImage = prefs.getString(userProfileImagePref);
  deleteExistUser();
  prefs = di.locator();
  prefs.setString(userIDPref, model.userId);
  prefs.setString(userNamePref, model.name ?? '');
  prefs.setString(userEmailPref, model.email ?? '');
  prefs.setString(userAgePref, model.age ?? '');
  final tokenToStore =
      (model.token != null && model.token!.isNotEmpty) ? model.token! : previousToken;
  if (tokenToStore != null && tokenToStore.isNotEmpty) {
    prefs.setString(authTokenPref, tokenToStore);
  }
  final profileToStore =
      model.profileImage ?? previousProfileImage ?? '';
  prefs.setString(userProfileImagePref, profileToStore);
  prefs.setBool(isUserLoggedInPref, true);
}




User getUser() {
  SharedPreferences prefs = di.locator();
  return User(
    userId: prefs.getString(userIDPref) ?? '',
    name: prefs.getString(userNamePref),
    email: prefs.getString(userEmailPref),
    age: prefs.getString(userAgePref),
    token: prefs.getString(authTokenPref),
    profileImage: prefs.getString(userProfileImagePref),
  );
}

Future<String?> getAuthToken() async {
  SharedPreferences prefs = di.locator();
  return prefs.getString(authTokenPref);
}


deleteExistUser() {
  SharedPreferences prefs = di.locator();
  prefs.remove(userIDPref);
  prefs.remove(userNamePref);
  prefs.remove(userEmailPref);
  prefs.remove(userAgePref);
  prefs.remove(authTokenPref);
  prefs.remove(userProfileImagePref);
  prefs.setBool(isUserLoggedInPref, false);
}


