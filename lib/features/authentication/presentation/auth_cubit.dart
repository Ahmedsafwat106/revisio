import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../domain/auth_repository.dart';
import '../../../core/services/secure_storage_service.dart';
part 'auth_state.dart';

@lazySingleton
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;
  final SecureStorageService _secureStorage;

  AuthCubit(this._repository, this._secureStorage) : super(AuthInitial());

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String userRole,
  }) async {
    emit(AuthLoading());
    final result = await _repository.register(
      fullName: fullName,
      email: email,
      password: password,
      userRole: userRole,
    );
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const AuthSuccess("Check your email")),
    );
  }

  Future<void> login(String email, String password) async {
    debugPrint('[auth] login() called for $email');
    emit(AuthLoading());
    debugPrint('[auth] emitted AuthLoading');
    try {
      final result = await _repository.login(email, password);
      debugPrint('[auth] login usecase returned: $result');
      result.fold(
        (failure) {
          debugPrint('[auth] login failed: ${failure.message}');
          emit(AuthFailure(failure.message));
        },
        (token) async {
          debugPrint('[auth] login succeeded, token: $token');
          final decodedToken = JwtDecoder.decode(token);
          final role = decodedToken['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'] ?? decodedToken['role'] ?? '';
          debugPrint('[auth] decoded role: $role');
          
          await _secureStorage.saveAccessToken(token);
          
          if (role.toLowerCase() == 'instructor') {
            debugPrint('[auth] emitting AuthAuthenticatedInstructor');
            emit(AuthAuthenticatedInstructor());
          } else if (role.toLowerCase() == 'student') {
            debugPrint('[auth] emitting AuthAuthenticatedStudent');
            emit(AuthAuthenticatedStudent());
          } else {
            debugPrint('[auth] invalid role, clearing storage...');
            _secureStorage.clearAll();
            debugPrint('[auth] emitting AuthUnauthenticated');
            emit(AuthUnauthenticated());
          }
        },
      );
    } catch (e, st) {
      debugPrint('[auth] login() threw: $e\n$st');
      emit(const AuthFailure('An unexpected error occurred.'));
    }
  }

  Future<void> forgetPassword(String email) async {
    emit(AuthLoading());
    final result = await _repository.forgetPassword(email);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const AuthSuccess("Password reset link sent")),
    );
  }

  Future<void> resetPassword(String email, String token, String newpassword) async {
    emit(AuthLoading());
    final result = await _repository.resetPassword(email, token, newpassword);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const AuthSuccess("Password reset successful!")),
    );
  }

  Future<void> logout() async {
    final bioEnabled = await _secureStorage.getBiometricCredentials() == 'true';
    await _repository.logout();
    await _secureStorage.clearAll(keepBiometricSession: bioEnabled);
    emit(AuthUnauthenticated());
  }

  Future<void> loginWithBiometrics() async {
    emit(AuthLoading());
    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken == null) {
        emit(const AuthFailure('No valid session found for biometric login.'));
        return;
      }
      
      final result = await _repository.refreshAccessToken(refreshToken);
      result.fold(
        (failure) {
          emit(AuthFailure(failure.message));
        },
        (token) async {
          final decodedToken = JwtDecoder.decode(token);
          final role = decodedToken['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'] ?? decodedToken['role'] ?? '';
          
          if (role.toLowerCase() == 'instructor') {
            emit(AuthAuthenticatedInstructor());
          } else if (role.toLowerCase() == 'student') {
            emit(AuthAuthenticatedStudent());
          } else {
            _secureStorage.clearAll();
            emit(AuthUnauthenticated());
          }
        },
      );
    } catch (e) {
      emit(const AuthFailure('An unexpected error occurred during biometric login.'));
    }
  }

  Future<void> restoreSession(String token) async {
    debugPrint('[auth_cubit] restoreSession start');
    debugPrint('[auth_cubit] decoding token...');
    Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
    String role = decodedToken['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'] ?? decodedToken['role'] ?? '';
    debugPrint('[auth_cubit] decoded role: $role');
    
    if (role.toLowerCase() == 'instructor') {
      debugPrint('[auth_cubit] emitting AuthAuthenticatedInstructor');
      emit(AuthAuthenticatedInstructor());
    } else if (role.toLowerCase() == 'student') {
      debugPrint('[auth_cubit] emitting AuthAuthenticatedStudent');
      emit(AuthAuthenticatedStudent());
    } else {
      debugPrint('[auth_cubit] invalid role, clearing storage...');
      await _secureStorage.clearAll();
      debugPrint('[auth_cubit] emitting AuthUnauthenticated');
      emit(AuthUnauthenticated());
    }
    debugPrint('[auth_cubit] restoreSession end');
  }

  void setUnauthenticated() {
    emit(AuthUnauthenticated());
  }
}
