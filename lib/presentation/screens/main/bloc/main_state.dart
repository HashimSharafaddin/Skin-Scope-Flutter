part of 'main_bloc.dart';

sealed class MainState extends Equatable {
  const MainState();

  @override
  List<Object?> get props => [];
}

final class MainInitial extends MainState {}

final class ArticlesLoading extends MainState {
  const ArticlesLoading();
}

final class ArticlesLoaded extends MainState {
  final List<ArticleModel> articles;
  const ArticlesLoaded({required this.articles});

  @override
  List<Object?> get props => [articles];
}

final class ArticlesError extends MainState {
  final String message;
  const ArticlesError({required this.message});

  @override
  List<Object?> get props => [message];
}


