import 'package:skin_scope/presentation/screens/diagnosesHistory/bloc/history_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../injection_container.dart' as di;
import '../../presentation/screens/auth/bloc/auth_bloc.dart';
import '../../presentation/screens/main/bloc/main_bloc.dart';
import '../../presentation/screens/newDiagnose/bloc/diagnose_bloc.dart';
import '../../routes/app_router.dart';
import '../theme.dart';


class SkinScopeApp extends StatefulWidget {

  const SkinScopeApp({super.key});


  @override
  State<SkinScopeApp> createState() => SkinScopeAppState();
}

class SkinScopeAppState extends State<SkinScopeApp> {

  var appRouter = AppRouter();

  @override
  Widget build(BuildContext context)  {
    return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => di.locator<AuthBloc>()),
          BlocProvider(create: (_) => di.locator<MainBloc>()),
          BlocProvider(create: (_) => di.locator<DiagnoseBloc>()),
          BlocProvider(create: (_) => di.locator<HistoryBloc>()),
        ],
        child: MyApp()
    );
  }
}


class MyApp extends StatelessWidget {

  MyApp({super.key});

  final appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return
          MaterialApp.router(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            debugShowCheckedModeBanner: false,
            title: 'Skin Scope',
            theme: AppTheme.themeData(context),
            routerDelegate: appRouter.delegate(),
            routeInformationParser: appRouter.defaultRouteParser(),
            routeInformationProvider: appRouter.routeInfoProvider(),

          );
      },
    );
  }
}
