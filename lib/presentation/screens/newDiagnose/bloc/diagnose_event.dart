
part of 'diagnose_bloc.dart';


sealed class DiagnoseEvent extends Equatable {
  const DiagnoseEvent();
  @override
  List<Object> get props => [];
}


class DiagnoseScreenStartEvent extends DiagnoseEvent {
  const DiagnoseScreenStartEvent();
}




class StartDiagnoseEvent extends DiagnoseEvent {
  final File file;
  final String fileName;
  final String? userId;
  const StartDiagnoseEvent({required this.file, required this.fileName,  this.userId });
}
