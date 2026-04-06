part of 'history_bloc.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object> get props => [];
}

final class HistoryInitial extends HistoryState {

}


final class HistoryScreenStarted extends HistoryState {}



class IsDataLoading extends HistoryState {
  final bool isLoading;
  IsDataLoading({required this.isLoading});
}


class IsDataError extends HistoryState {

  final String error;
  IsDataError({required this.error});

  @override
  String toString() => ' IsDataError { error: $error }';
}


final class GetHistoryListSuccess extends HistoryState {
  final List<HistoryModel> historyList;
  GetHistoryListSuccess({required this.historyList});
}

final class DeleteHistoryITemSuccess extends HistoryState {
  final String message;
  DeleteHistoryITemSuccess({required this.message});
}
