import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import '../domain/models/article_model.dart';
import '../domain/models/health_tip.dart';
import '../domain/models/processing_result.dart';
import '../presentation/screens/auth/views/login_screen.dart';
import '../presentation/screens/auth/views/register_screen.dart';
import '../presentation/screens/editProfile/edit_profile_screen.dart';
import '../presentation/screens/home/views/home_screen.dart';
import '../presentation/screens/news/news_details_screen.dart';
import '../presentation/screens/main/views/main_screen.dart';
import '../presentation/screens/onboarding/onboarding_screen.dart';
import '../presentation/screens/diagnoseResult/view/diagnose_result_screen.dart';
import '../presentation/screens/profile/view/profile_screen.dart';
import '../presentation/screens/splash/views/splash_screen.dart';
import '../presentation/screens/newDiagnose/views/diagnose_screen.dart';
import '../presentation/screens/diagnosesHistory/views/history_screen.dart';
import '../presentation/screens/about/view/about_screen.dart';
import '../presentation/screens/privacyPolicy/view/privacy_policy_screen.dart';
import '../presentation/screens/tipDetails/view/tip_details_screen.dart';


part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends _$AppRouter {




  AppRouter();

  @override
  List<AutoRoute> get routes => <AutoRoute>[


    CustomRoute(
      initial: true,
      path: '/splash',
      page: SplashRoute.page,
      keepHistory: false,
      durationInMilliseconds: 50,
      reverseDurationInMilliseconds: 1,
      transitionsBuilder: TransitionsBuilders.fadeIn,

    ),



    CustomRoute(
      initial: false,
      path: '/onboarding',
      page: OnboardingRoute.page,
      keepHistory: false,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,

    ),


    CustomRoute(
      initial: false,
      path: '/register',
      page: RegisterRoute.page,
      keepHistory: false,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,

    ),


    CustomRoute(
      initial: false,
      path: '/login',
      page: LoginRoute.page,
      keepHistory: false,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,

    ),



    CustomRoute(
      initial: false,
      path: '/profile',
      page: ProfileRoute.page,
      keepHistory: false,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),

    CustomRoute(
      initial: false,
      path: '/edit_profile',
      page: EditProfileRoute.page,
      keepHistory: false,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),


    // Standalone history route (top-level). This is required because `MainScreen`
    // currently uses a manual PageView and does not host AutoRoute nested children.
    CustomRoute(
      initial: false,
      path: '/history',
      page: HistoryRoute.page,
      keepHistory: true,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),


    CustomRoute(
      initial: false,
      path: '/main',
      page: MainRoute.page,
      keepHistory: true,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 1,
      transitionsBuilder: TransitionsBuilders.fadeIn,
      children: [


        CustomRoute(
          initial: true,
          path: 'home',
          page: HomeRoute.page,
          keepHistory: false,
          durationInMilliseconds: 500,
          reverseDurationInMilliseconds: 500,
          transitionsBuilder: TransitionsBuilders.fadeIn,
        ),


        CustomRoute(
          initial: false,
          path: 'diagnose',
          page: DiagnoseRoute.page,
          keepHistory: true,
          durationInMilliseconds: 100,
          reverseDurationInMilliseconds: 100,
          transitionsBuilder: TransitionsBuilders.fadeIn,
        ),
      ]

    ),



    CustomRoute(
      initial: false,
      path: '/diagnoseResult',
      page: DiagnoseResultRoute.page,
      keepHistory: true,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),


    CustomRoute(
      initial: false,
      path: '/infoDetails',
      page: NewsDetailsRoute.page,
      keepHistory: true,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),

    CustomRoute(
      initial: false,
      path: '/about',
      page: AboutRoute.page,
      keepHistory: true,
      durationInMilliseconds: 400,
      reverseDurationInMilliseconds: 400,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),

    CustomRoute(
      initial: false,
      path: '/privacyPolicy',
      page: PrivacyPolicyRoute.page,
      keepHistory: true,
      durationInMilliseconds: 400,
      reverseDurationInMilliseconds: 400,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),

    CustomRoute(
      initial: false,
      path: '/tipDetails',
      page: TipDetailsRoute.page,
      keepHistory: true,
      durationInMilliseconds: 500,
      reverseDurationInMilliseconds: 500,
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),







  ];
}
