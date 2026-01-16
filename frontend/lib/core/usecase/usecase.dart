import 'package:equatable/equatable.dart';

/// Clean Architecture UseCase Arayüzü
///
/// [Type]: UseCase'in başarılı durumda döndüreceği veri tipi (Örn: UserEntity, void, bool)
/// [Params]: UseCase'in çalışması için gereken parametre sınıfı
abstract class UseCase<Type, Params> {
  Future<Type> call(Params params);
}

/// Parametre gerektirmeyen UseCase'ler için kullanılan boş sınıf.
/// Örn: GetMyProfileUseCase(NoParams())
class NoParams extends Equatable {
  @override
  List<Object> get props => [];
}