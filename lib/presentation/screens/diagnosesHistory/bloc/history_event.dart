part of 'history_bloc.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object> get props => [];
}


class HistoryScreenStartEvent extends HistoryEvent {
  const HistoryScreenStartEvent();
}


class GetDataFromServer extends HistoryEvent {

  final String userId;
  const GetDataFromServer({required this.userId });
}


class DeleteHistoryItemEvent extends HistoryEvent {

  final String userId;
  final String historyId;
  const DeleteHistoryItemEvent({required this.userId ,required this.historyId });
}
