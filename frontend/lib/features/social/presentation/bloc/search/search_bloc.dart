import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:super_app/core/utils/logger.dart';
import 'package:super_app/features/social/domain/entities/trending_topic_entity.dart';
import 'package:super_app/features/social/domain/repositories/post_repository.dart'; // YENİ
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

part 'search_event.dart';
part 'search_state.dart';

const _duration = Duration(milliseconds: 300);

EventTransformer<Event> debounce<Event>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final UserRepository _userRepository;
  final PostRepository _postRepository; // YENİ

  SearchBloc({
    required UserRepository userRepository,
    required PostRepository postRepository, // YENİ
  })  : _userRepository = userRepository,
        _postRepository = postRepository,
        super(const SearchState()) {

    // Event Handlerlar
    on<SearchLoadTrending>(_onLoadTrending); // YENİ
    on<SearchQueryChanged>(_onSearchQueryChanged, transformer: debounce(_duration));
    on<SearchCleared>(_onSearchCleared);
  }

  // Trendleri Yükle (YENİ)
  Future<void> _onLoadTrending(SearchLoadTrending event, Emitter<SearchState> emit) async {
    // Mevcut state'i koru, sadece trendleri yüklemeye başla
    try {
      final trends = await _postRepository.getTrendingHashtags();
      emit(state.copyWith(trendingTopics: trends));
    } catch (e) {
      // Trendler yüklenemezse sessizce geçebilir veya loglayabiliriz
      Logger.d(() => "Trendler yüklenirken hata: $e");
    }
  }

  Future<void> _onSearchQueryChanged(SearchQueryChanged event, Emitter<SearchState> emit) async {
    final query = event.query;
    if (query.isEmpty) {
      // Query boşsa success durumuna dön ki trendleri göstersin (users listesi boş gider)
      return emit(state.copyWith(query: "", status: SearchStatus.initial, users: []));
    }

    emit(state.copyWith(status: SearchStatus.loading, query: query));

    try {
      // Backend'de arama yap (Mevcut logic: Kullanıcı arama)
      // İstersen burada hem kullanıcı hem post arayıp birleştirebilirsin.
      final users = await _userRepository.getUserProfile(userId: query); // Not: Bu metod isimlendirmesi 'searchUsers' olmalıydı ama şimdilik böyle
      // Eğer searchUsers metodun varsa onu kullan:
      // final users = await _userRepository.searchUsers(query);

      emit(state.copyWith(status: SearchStatus.success, users: [users])); // Tekil döndüğü için listeye aldık
    } catch (e) {
      emit(state.copyWith(status: SearchStatus.failure, errorMessage: "Arama başarısız"));
    }
  }

  void _onSearchCleared(SearchCleared event, Emitter<SearchState> emit) {
    emit(state.copyWith(
      query: '',
      status: SearchStatus.initial,
      users: [],
    ));
  }
}