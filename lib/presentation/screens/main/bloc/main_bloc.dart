import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:skin_scope/domain/models/article_model.dart';
import 'package:skin_scope/domain/repository/app_repository.dart';

part 'main_event.dart';
part 'main_state.dart';

class MainBloc extends Bloc<MainEvent, MainState> {
  final AppRepository repository;

  MainBloc({required this.repository}) : super(MainInitial()) {
    on<MainEvent>(_mapEventToState);
  }

  MainState get initialState => MainInitial();

  Future<void> _mapEventToState(MainEvent event, Emitter<MainState> emit) async {
    if (event is LoadArticlesEvent) {
      emit(const ArticlesLoading());

      try {
        final errors = <String>[];

        Future<List<ArticleModel>> safe(
          Future<List<ArticleModel>> Function() fn,
          String tag,
        ) async {
          try {
            return await fn();
          } catch (e) {
            errors.add('$tag: $e');
            return <ArticleModel>[];
          }
        }

        // Fetch each source separately (then merge).
        final results = await Future.wait<List<ArticleModel>>([
          safe(
            () => repository.fetchSkinCareArticlesFromGNews(
              query: event.query ?? 'skincare tips',
              lang: event.lang ?? 'en',
            ),
            'gnews',
          ),
          safe(
            () => repository.fetchArticlesFromNewsApi(query: 'البشرة'),
            'newsapi',
          ),
          safe(
            () => repository.fetchArticlesFromNewsData(queryInTitle: 'البشرة', language: 'ar'),
            'newsdata',
          ),
        ]);

        final merged = <ArticleModel>[];
        for (final list in results) {
          merged.addAll(list);
        }

        // De-dupe by URL when possible.
        final byKey = <String, ArticleModel>{};
        for (final a in merged) {
          final url = (a.url ?? '').trim();
          final key = url.isNotEmpty
              ? url
              : '${a.provider ?? ''}::${a.sourceName ?? ''}::${a.title ?? ''}::${a.publishedAt?.toIso8601String() ?? ''}';
          byKey.putIfAbsent(key, () => a);
        }

        final finalList = byKey.values.toList();
        finalList.sort((a, b) {
          final ad = a.publishedAt;
          final bd = b.publishedAt;
          if (ad == null && bd == null) return 0;
          if (ad == null) return 1;
          if (bd == null) return -1;
          return bd.compareTo(ad);
        });

        if (finalList.isEmpty && errors.isNotEmpty) {
          emit(ArticlesError(message: errors.join(' | ')));
          return;
        }

        emit(ArticlesLoaded(articles: finalList));
        return;
      } catch (e) {
        emit(ArticlesError(message: e.toString()));
        return;
      }
    }
  }
}


