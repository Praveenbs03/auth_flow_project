import 'package:auth_flow/core/error/exception.dart';
import 'package:auth_flow/core/error/failures.dart';
import 'package:auth_flow/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:auth_flow/features/auth/data/datasources/auth_remote_database.dart';
import 'package:auth_flow/features/auth/domain/entity/user_entity.dart';
import 'package:auth_flow/features/auth/domain/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource authRemoteDataSource;
  final AuthLocalDatasource authLocalDatasource;

  AuthRepositoryImpl({
    required this.authRemoteDataSource,
    required this.authLocalDatasource,
  });

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final user = await authLocalDatasource.getcachedUser();
      return Right(user);
    } 
    catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> isAuthenticated() async{
    try{
      final token = await authLocalDatasource.getCachedToken();
      return Right(token != null);

    }
    catch (e){
      return Left(CacheFailure());
    }

  }

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await authRemoteDataSource.login(email, password);
      await authLocalDatasource.cacheToken('mock_token_${user.id}');
      await authLocalDatasource.cacheUser(user);
      return Right(user);
    } on InvalidCredentialsException {
      return Left(InvalidCredentialsFailure());
    } on ServerException {
      return Left(ServerFailure());
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await authRemoteDataSource.logout();
      await authLocalDatasource.clearToken();
      return Right(null);
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}
