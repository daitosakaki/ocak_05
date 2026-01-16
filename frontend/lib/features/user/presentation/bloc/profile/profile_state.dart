import 'package:equatable/equatable.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';

enum ProfileStatus { initial, loading, success, failure }

class ProfileState extends Equatable {
  final ProfileStatus status;
  final UserEntity? user; // Görüntülenen kullanıcı
  final bool isMyProfile; // Kendi profilim mi?
  final String? errorMessage;
  final String? successMessage; // İşlem başarılı mesajı (Toast için)

  // --- UI Loading Durumları ---
  // Tüm sayfa değil, sadece ilgili butonun loading dönmesi için:
  final bool isFollowActionLoading;
  final bool isBlockActionLoading;
  final bool isReportActionLoading;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.isMyProfile = false,
    this.errorMessage,
    this.successMessage,
    this.isFollowActionLoading = false,
    this.isBlockActionLoading = false,
    this.isReportActionLoading = false,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    UserEntity? user,
    bool? isMyProfile,
    String? errorMessage,
    String? successMessage,
    bool? isFollowActionLoading,
    bool? isBlockActionLoading,
    bool? isReportActionLoading,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      isMyProfile: isMyProfile ?? this.isMyProfile,
      // Mesajları null geçebilmek için özel kontrol gerekebilir ama
      // basit copyWith mantığında yeni değer null ise eskisi korunur.
      // Burada hata ve başarı mesajlarını her state değişiminde temizlemek isteyebilirsiniz.
      // Bu örnekte, argüman olarak verilirse güncelle, verilmezse null yap mantığı yerine
      // standart copyWith kullanıyoruz. UI tarafında BlocListener ile dinleyip null yapmak daha sağlıklıdır.
      errorMessage: errorMessage,
      successMessage: successMessage,
      isFollowActionLoading: isFollowActionLoading ?? this.isFollowActionLoading,
      isBlockActionLoading: isBlockActionLoading ?? this.isBlockActionLoading,
      isReportActionLoading: isReportActionLoading ?? this.isReportActionLoading,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    isMyProfile,
    errorMessage,
    successMessage,
    isFollowActionLoading,
    isBlockActionLoading,
    isReportActionLoading,
  ];
}