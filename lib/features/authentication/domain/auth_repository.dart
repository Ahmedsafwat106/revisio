import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/services/secure_storage_service.dart';
import '../data/auth_data_source.dart';

@lazySingleton
class AuthRepository {
  final AuthDataSource _dataSource;
  final SecureStorageService _secureStorage;

  AuthRepository(this._dataSource, this._secureStorage);

  Future<Either<Failure, void>> register({
    required String fullName,
    required String email,
    required String password,
    required String userRole,
  }) async {
    try {
      final response = await _dataSource.register(
        fullName: fullName,
        email: email,
        password: password,
        userRole: userRole,
      );
      if (response.success) {
        return const Right(null);
      } else {
        return Left(ServerFailure(response.message ?? 'Registration failed'));
      }
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?['message'] ?? e.message ?? 'Registration failed'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, String>> login(String email, String password) async {
    try {
      final response = await _dataSource.login(email, password);
      if (response.success && response.data != null) {
        final token = response.data!['token'] as String;
        final refreshToken = response.data!['refreshToken'] as String;
        final userId = response.data!['userId'] as String;

        // We'll let the Cubit do the decoding and logic for routing.
        // We'll just save the tokens and email.
        
        await _secureStorage.saveAccessToken(token);
        await _secureStorage.saveRefreshToken(refreshToken);
        await _secureStorage.saveUserId(userId);
        await _secureStorage.saveEmail(email);
        
        return Right(token);
      } else {
        return Left(ServerFailure(response.message ?? 'Login failed'));
      }
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?['message'] ?? e.message ?? 'Login failed'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, void>> forgetPassword(String email) async {
    try {
      final response = await _dataSource.forgetPassword(email, 'revisio://reset-password');
      if (response.success) {
        return const Right(null);
      } else {
        return Left(ServerFailure(response.message ?? 'Failed to send reset link'));
      }
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?['message'] ?? e.message ?? 'Failed to send reset link'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, void>> resetPassword(String email, String token, String newpassword) async {
    try {
      final response = await _dataSource.resetPassword(email, token, newpassword);
      if (response.success) {
        return const Right(null);
      } else {
        return Left(ServerFailure(response.message ?? 'Password reset failed'));
      }
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?['message'] ?? e.message ?? 'Password reset failed'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<void> logout() async {
    final bioEnabled = await _secureStorage.getBiometricCredentials() == 'true';
    await _secureStorage.deleteTokens(keepRefreshToken: bioEnabled);
  }

  Future<Either<Failure, String>> refreshAccessToken(String refreshToken) async {
    try {
      final response = await _dataSource.generateAccessToken(refreshToken);
      if (response.success && response.data != null) {
        final token = response.data!['token'] as String;
        final newRefreshToken = response.data!['refreshToken'] as String;

        await _secureStorage.saveAccessToken(token);
        await _secureStorage.saveRefreshToken(newRefreshToken);
        
        return Right(token);
      } else {
        return Left(ServerFailure(response.message ?? 'Refresh token failed'));
      }
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?['message'] ?? e.message ?? 'Refresh token failed'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
