import 'package:auth_flow/core/error/failures.dart';
import 'package:auth_flow/core/usecases/usecase.dart';
import 'package:auth_flow/features/auth/domain/entity/user_entity.dart';
import 'package:auth_flow/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class LoginUsecase implements Usecase<UserEntity, LoginParams> {
  final AuthRepository repository;

  LoginUsecase({required this.repository});

  @override
  Future<Either<Failure, UserEntity>> call(params) async {
    return await repository.login(
      email: params.email,
      password: params.password,
    );
  }
}

class LoginParams {
  final String email;
  final String password;

  LoginParams({required this.email, required this.password});
}
