import 'package:equatable/equatable.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';

enum EditProfileStatus { initial, loading, success, failure }

class EditProfileState extends Equatable {
  final EditProfileStatus status;
  final UserEntity? user; // Güncel kullanıcı verisi
  final String? errorMessage;

  const EditProfileState({
    this.status = EditProfileStatus.initial,
    this.user,
    this.errorMessage,
  });

  EditProfileState copyWith({
    EditProfileStatus? status,
    UserEntity? user,
    String? errorMessage,
  }) {
    return EditProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage, // Hata mesajı null geçilebilir (reset için)
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}