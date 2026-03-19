import 'package:auth_flow/core/error/failures.dart';
import 'package:auth_flow/core/usecases/usecase.dart';
import 'package:auth_flow/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class LogoutUsecase implements Usecase<void, NoParams> {
  final AuthRepository repository;

  LogoutUsecase({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.logout();
  }
}
