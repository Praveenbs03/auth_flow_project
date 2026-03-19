import 'package:auth_flow/core/error/failures.dart';
import 'package:auth_flow/core/usecases/usecase.dart';
import 'package:auth_flow/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class CheckAuthUsecase implements Usecase<bool, NoParams> {
  final AuthRepository repository;

  CheckAuthUsecase({required this.repository});

  @override
  Future<Either<Failure, bool>> call(NoParams params) async{
    return await repository.isAuthenticated();
  }
}
