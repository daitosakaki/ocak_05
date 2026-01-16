import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:super_app/features/user/domain/repositories/user_repository.dart';

// --- EVENT ---
abstract class FollowRequestsEvent extends Equatable {
  const FollowRequestsEvent();
  @override
  List<Object> get props => [];
}

class LoadFollowRequests extends FollowRequestsEvent {}

class AcceptFollowRequest extends FollowRequestsEvent {
  final String userId; // İsteği kabul edilecek kişi
  const AcceptFollowRequest(this.userId);
}

class RejectFollowRequest extends FollowRequestsEvent {
  final String userId;
  const RejectFollowRequest(this.userId);
}

// --- STATE ---
enum FollowRequestsStatus { initial, loading, loaded, error }

class FollowRequestsState extends Equatable {
  final FollowRequestsStatus status;
  // İstekleri şimdilik basit bir liste olarak tutuyoruz.
  // Gerçekte {requestId, user, date} içeren bir model olması daha iyidir.
  // Burada kolaylık olsun diye UserEntity listesi varsayıyoruz veya
  // backend'den dönen dynamic yapıyı ui için map'lemeniz gerekebilir.
  // Basitlik adına List<dynamic> diyelim.
  final List<dynamic> requests;
  final String errorMessage;

  const FollowRequestsState({
    this.status = FollowRequestsStatus.initial,
    this.requests = const [],
    this.errorMessage = '',
  });

  FollowRequestsState copyWith({
    FollowRequestsStatus? status,
    List<dynamic>? requests,
    String? errorMessage,
  }) {
    return FollowRequestsState(
      status: status ?? this.status,
      requests: requests ?? this.requests,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object> get props => [status, requests, errorMessage];
}

// --- BLOC ---
class FollowRequestsBloc extends Bloc<FollowRequestsEvent, FollowRequestsState> {
  final UserRepository userRepository;

  FollowRequestsBloc({required this.userRepository}) : super(const FollowRequestsState()) {
    on<LoadFollowRequests>(_onLoadRequests);
    on<AcceptFollowRequest>(_onAcceptRequest);
    on<RejectFollowRequest>(_onRejectRequest);
  }

  Future<void> _onLoadRequests(LoadFollowRequests event, Emitter<FollowRequestsState> emit) async {
    emit(state.copyWith(status: FollowRequestsStatus.loading));
    try {
      final requests = await userRepository.getFollowRequests();
      emit(state.copyWith(status: FollowRequestsStatus.loaded, requests: requests));
    } catch (e) {
      emit(state.copyWith(status: FollowRequestsStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onAcceptRequest(AcceptFollowRequest event, Emitter<FollowRequestsState> emit) async {
    try {
      await userRepository.acceptFollowRequest(userId: event.userId);
      // Listeden çıkar
      final updatedList = List.from(state.requests)
        ..removeWhere((r) => r['user']['_id'] == event.userId || r['user']['id'] == event.userId);

      emit(state.copyWith(requests: updatedList));
    } catch (e) {
      // Hata yönetimi (Toast gösterilebilir)
    }
  }

  Future<void> _onRejectRequest(RejectFollowRequest event, Emitter<FollowRequestsState> emit) async {
    try {
      await userRepository.rejectFollowRequest(userId: event.userId);
      // Listeden çıkar
      final updatedList = List.from(state.requests)
        ..removeWhere((r) => r['user']['_id'] == event.userId || r['user']['id'] == event.userId);

      emit(state.copyWith(requests: updatedList));
    } catch (e) {
      // Hata yönetimi
    }
  }
}