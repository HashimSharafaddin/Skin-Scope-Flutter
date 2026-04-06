import 'package:bloc/bloc.dart';
import 'package:skin_scope/data/network/utils/request_body.dart';
import 'package:skin_scope/domain/models/history.dart';
import 'package:skin_scope/domain/request/main_request.dart';
import 'package:skin_scope/domain/response/history_list_response.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/network/utils/api_callBack.dart';
import '../../../../domain/repository/app_repository.dart';
import '../../../../utils/shared_prefrences_helper.dart';

part 'history_event.dart';
part 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {

  final AppRepository repository;

  HistoryBloc({required this.repository}):super(HistoryInitial()) {on<HistoryEvent>(_mapHistoryEventToState);}

  HistoryState get initialState => HistoryInitial();


  _mapHistoryEventToState(HistoryEvent event, Emitter<HistoryState> state) async {
    if(event is HistoryScreenStartEvent){
      emit(HistoryScreenStarted());
    }


    if(event is GetDataFromServer){

      var user = getUser();
      var req = MainRequest(UserId: user.userId);


      emit(IsDataLoading(isLoading: true));

      await repository.getUploadsHistoryList(AppRequestBody(value: req),  callBack: ApiCallBack<HistoryListResponse>(
          onSuccess: (response)  {
            emit(IsDataLoading(isLoading: false));
            emit(GetHistoryListSuccess(historyList: response.historyList!));
          },
          onError: (result)  {
            emit(IsDataLoading(isLoading: false));
            emit(IsDataError(error: result.ErrMsg.toString()));
          })
      );

    }

    if(event is DeleteHistoryItemEvent){

      var user = getUser();
      Map<String, dynamic> myFields = {
        'historyId': event.historyId,
        'userId': user.userId,
      };
      var req = MainRequest(UserId: user.userId, body:  myFields);
      emit(IsDataLoading(isLoading: true));
      await repository.deleteHistoryItem(AppRequestBody(value: req),  callBack: ApiCallBack<String>(
          onSuccess: (response)  {
            emit(IsDataLoading(isLoading: false));
            emit(DeleteHistoryITemSuccess(message: response));
          },
          onError: (result)  {
            emit(IsDataLoading(isLoading: false));
            emit(IsDataError(error: result.ErrMsg.toString()));
          })
      );

    }
  }
}
