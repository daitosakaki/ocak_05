import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// Profil verilerini yükle
/// [userId] null ise "Kendi Profilimi" yükler.
/// [userId] dolu ise "O Kullanıcının Profilini" yükler.
class LoadProfileEvent extends ProfileEvent {
  final String? userId;

  const LoadProfileEvent({this.userId});

  @override
  List<Object?> get props => [userId];
}

/// Takip Et / Takipten Çık butonuna basıldığında
class ToggleFollowEvent extends ProfileEvent {
  final String userId;

  const ToggleFollowEvent(this.userId);

  @override
  List<Object> get props => [userId];
}

/// Kullanıcıyı Engelle / Engelini Kaldır
class BlockUserEvent extends ProfileEvent {
  final String userId;

  const BlockUserEvent(this.userId);

  @override
  List<Object> get props => [userId];
}

/// Kullanıcıyı Raporla
class ReportUserEvent extends ProfileEvent {
  final String userId;
  final String reason;
  final String description;

  const ReportUserEvent({
    required this.userId,
    required this.reason,
    required this.description,
  });

  @override
  List<Object> get props => [userId, reason, description];
}