part of 'diagnose_bloc.dart';

sealed class DiagnoseState extends Equatable {
  const DiagnoseState();

  @override
  List<Object> get props => [];
}

final class DiagnoseInitial extends DiagnoseState {}



final class DiagnoseScreenStarted extends DiagnoseState {}





class IsDataLoading extends DiagnoseState {
  final bool isLoading;
  const IsDataLoading({required this.isLoading});
}


class IsProcessError extends DiagnoseState {

  final String error;
  IsProcessError({required this.error});


  @override
  String toString() => ' IsDataError { error: $error }';
}

final class ProcessSuccess extends DiagnoseState {
  final ProcessingResultModel processingResult;
  ProcessSuccess({required this.processingResult});
}
