import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:skin_scope/data/network/utils/request_body.dart';
import 'package:skin_scope/domain/models/user.dart';
import 'package:skin_scope/domain/request/main_request.dart';
import 'package:skin_scope/domain/response/login_response.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';
import 'package:equatable/equatable.dart';
import 'package:skin_scope/data/network/utils/api_callBack.dart';
import 'package:skin_scope/domain/repository/app_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {


  final AppRepository repository;

  AuthBloc({required this.repository}):super(AuthInitial()) {on<AuthEvent>(_mapAuthEventToState);}

  AuthState get initialState => AuthInitial();



  _mapAuthEventToState(AuthEvent event, Emitter<AuthState> state) async {


    if (event is RegisterNewUserEvent) {
      Map<String, dynamic> myFields = {
        'email': event.email,
        'name': event.name,
        'age': event.age,
        'password': event.password,
      };
      var request = MainRequest(body: myFields);

      emit(AuthLoading(isLoading: true));

      await repository.registerUser(AppRequestBody(value: request), callBack: ApiCallBack<LoginResponse>(
          onSuccess: (response)  {
            emit(AuthLoading(isLoading: false));
            emit(UserRegisteredSuccessful(userModel: response.userObject!));
          },
          onError: (result)  {
            emit(AuthLoading(isLoading: false));
            emit(UserAuthenticationError(error: result.ErrMsg.toString()));
          })
      );

    }

    if(event is LoginUserEvent){

      var request = MainRequest(body: {'username': event.email, 'password': event.password} );
      emit(AuthLoading(isLoading: true));
      await repository.checkLogin(AppRequestBody(value: request), callBack: ApiCallBack<LoginResponse>(
          onSuccess: (response)  {
            emit(AuthLoading(isLoading: false));
            emit(UserLoginSuccessful(userModel: response.userObject!));
          },
          onError: (result)  {
            emit(AuthLoading(isLoading: false));
            emit(UserAuthenticationError(error: result.ErrMsg.toString()));
          })
      );
    }

    if (event is EditUserDataEvent) {
      var uId = getUser().userId;
      final myFields = <String, dynamic>{
        'userId': uId,
      };
      if (event.email != null) myFields['email'] = event.email;
      if (event.name != null) myFields['name'] = event.name;
      if (event.age != null) myFields['age'] = event.age;
      if (event.password != null && event.password!.isNotEmpty) myFields['current_password'] = event.password;
      if (event.newPassword != null && event.newPassword!.isNotEmpty) myFields['new_password'] = event.newPassword;

      var request = MainRequest(body: myFields);
      emit(AuthLoading(isLoading: true));

      await repository.editUserInfo(AppRequestBody(value: request), callBack: ApiCallBack<LoginResponse>(
          onSuccess: (response)  {
            emit(AuthLoading(isLoading: false));
            emit(UserRegisteredSuccessful(userModel: response.userObject!));
          },
          onError: (result)  {
            emit(AuthLoading(isLoading: false));
            emit(UserAuthenticationError(error: result.ErrMsg.toString()));
          })
      );

    }

    if (event is UploadProfileImageEvent) {
      emit(AuthLoading(isLoading: true));
      final file = File(event.imagePath);
      await repository.uploadProfileImage(file, event.fileName, callBack: ApiCallBack<LoginResponse>(
        onSuccess: (response) {
          emit(AuthLoading(isLoading: false));
          final u = response.userObject;
          if (u != null) {
            emit(UserRegisteredSuccessful(userModel: u));
          } else {
            emit(UserAuthenticationError(error: 'Invalid server response'));
          }
        },
        onError: (result) {
          emit(AuthLoading(isLoading: false));
          emit(UserAuthenticationError(error: result.ErrMsg.toString()));
        },
      ));
    }



  }


}
