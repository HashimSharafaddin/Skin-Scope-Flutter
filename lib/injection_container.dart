import 'package:skin_scope/domain/repository/app_repository.dart';
import 'package:skin_scope/presentation/screens/auth/bloc/auth_bloc.dart';
import 'package:skin_scope/presentation/screens/main/bloc/main_bloc.dart';
import 'package:skin_scope/presentation/screens/newDiagnose/bloc/diagnose_bloc.dart';
import 'package:skin_scope/presentation/screens/diagnosesHistory/bloc/history_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/network/client/dio_client.dart';
import 'data/network/utils/request_manager.dart';


final locator = GetIt.instance;
Future<void> init() async {

  final sharedPreferences = await SharedPreferences.getInstance();
  locator.registerLazySingleton(() => sharedPreferences);


  locator.registerLazySingleton(() => Api());
  locator.registerLazySingleton(() => RequestManager(api: locator()));
  locator.registerLazySingleton(() => AppRepository(requestManager: locator()));


  locator.registerLazySingleton(() => AuthBloc(repository: locator()));
  locator.registerLazySingleton(() => MainBloc(repository: locator()));
  locator.registerLazySingleton(() => DiagnoseBloc(repository: locator()));
  locator.registerLazySingleton(() => HistoryBloc(repository: locator()));




}
