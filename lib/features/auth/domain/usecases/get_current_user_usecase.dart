import 'package:auth_flow/core/error/failures.dart';
import 'package:auth_flow/core/usecases/usecase.dart';
import 'package:auth_flow/features/auth/domain/entity/user_entity.dart';
import 'package:auth_flow/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class GetCurrentUserUsecase implements Usecase<UserEntity?, NoParams> {
  final AuthRepository repository;

  GetCurrentUserUsecase({required this.repository});

  @override
  Future<Either<Failure, UserEntity?>> call(NoParams params) async {
    return await repository.getCurrentUser();
  }
}
