import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:skin_scope/domain/repository/app_repository.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/network/utils/api_callBack.dart';
import '../../../../domain/models/processing_result.dart';

part 'diagnose_event.dart';
part 'diagnose_state.dart';

class DiagnoseBloc extends Bloc<DiagnoseEvent, DiagnoseState> {

  final AppRepository repository;

  DiagnoseBloc({required this.repository}):super(DiagnoseInitial()) {on<DiagnoseEvent>(_mapDiagnoseEventToState);}

  DiagnoseState get initialState => DiagnoseInitial();



  _mapDiagnoseEventToState(DiagnoseEvent event, Emitter<DiagnoseState> state) async {

    if(event is DiagnoseScreenStartEvent){
      emit(DiagnoseScreenStarted());
    }



    if(event is StartDiagnoseEvent){


      var user = getUser();

      emit(IsDataLoading(isLoading: true));

      await repository.uploadImage(event.file, event.fileName, user.userId, callBack: ApiCallBack<ProcessingResultModel>(
      onSuccess: (response)  {
        emit(IsDataLoading(isLoading: false));
        emit(ProcessSuccess(processingResult: response));
      },
      onError: (result)  {
         emit(IsDataLoading(isLoading: false));
         emit(IsProcessError(error: result.ErrMsg.toString()));

      })
      );

    }
  }

}
