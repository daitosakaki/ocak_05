part of 'search_bloc.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object> get props => [];
}

/// Arama sorgusu değiştiğinde tetiklenir (Mevcut)
class SearchQueryChanged extends SearchEvent {
  final String query;
  const SearchQueryChanged(this.query);

  @override
  List<Object> get props => [query];
}

/// Arama temizlendiğinde (Mevcut)
class SearchCleared extends SearchEvent {}

/// Sayfa ilk açıldığında trendleri yüklemek için (YENİ)
class SearchLoadTrending extends SearchEvent {}