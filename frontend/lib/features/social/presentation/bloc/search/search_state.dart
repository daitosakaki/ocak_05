part of 'search_bloc.dart';

enum SearchStatus { initial, loading, success, failure }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.users = const <UserEntity>[],
    this.trendingTopics = const <TrendingTopicEntity>[],
    this.errorMessage,
    this.query = '',
  });

  final SearchStatus status;
  final List<UserEntity> users;
  final List<TrendingTopicEntity> trendingTopics;
  final String? errorMessage;
  final String query;

  SearchState copyWith({
    SearchStatus? status,
    List<UserEntity>? users,
    List<TrendingTopicEntity>? trendingTopics,
    String? errorMessage,
    String? query,
  }) {
    return SearchState(
      status: status ?? this.status,
      users: users ?? this.users,
      trendingTopics: trendingTopics ?? this.trendingTopics, // YENİ
      errorMessage: errorMessage ?? this.errorMessage,
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [status, users, trendingTopics, errorMessage, query];
}