part of 'main_bloc.dart';

sealed class MainEvent extends Equatable {
  const MainEvent();

  @override
  List<Object?> get props => [];
}

class LoadArticlesEvent extends MainEvent {
  final String? query;
  final String? lang;

  const LoadArticlesEvent({this.query, this.lang});

  @override
  List<Object?> get props => [query, lang];
}


