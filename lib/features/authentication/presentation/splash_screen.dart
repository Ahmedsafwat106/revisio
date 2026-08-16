import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/services/secure_storage_service.dart';
import 'auth_cubit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    debugPrint('[splash] _checkSession start');
    final secureStorage = getIt<SecureStorageService>();

    debugPrint('[splash] reading access token...');
    final accessToken = await secureStorage.getAccessToken();
    debugPrint('[splash] access token read: ${accessToken != null}');

    debugPrint('[splash] reading refresh token...');
    final refreshToken = await secureStorage.getRefreshToken();
    debugPrint('[splash] refresh token read: ${refreshToken != null}');

    if (accessToken != null && !JwtDecoder.isExpired(accessToken)) {
      debugPrint('[splash] access token valid, calling _routeBasedOnToken');
      await _routeBasedOnToken(accessToken);
      debugPrint('[splash] _routeBasedOnToken returned');
      return;
    }

    if (accessToken != null && refreshToken != null) {
      debugPrint('[splash] attempting token refresh...');
      try {
        final dio = getIt<Dio>(instanceName: 'refreshDio');
        final response = await dio.post('/api/auth/generate-access-token', data: {'token': refreshToken});
        debugPrint('[splash] refresh response status: ${response.statusCode}');
        if (response.statusCode == 200 && response.data != null && response.data['data'] != null) {
          final newAccessToken = response.data['data']['token'];
          final newRefreshToken = response.data['data']['refreshToken'];
          await secureStorage.saveAccessToken(newAccessToken);
          await secureStorage.saveRefreshToken(newRefreshToken);
          debugPrint('[splash] new tokens saved, calling _routeBasedOnToken');
          await _routeBasedOnToken(newAccessToken);
          debugPrint('[splash] _routeBasedOnToken returned (after refresh)');
          return;
        }
      } catch (e) {
        debugPrint('[splash] refresh token failed: $e');
      }
    }

    debugPrint('[splash] no valid session, clearing storage and checking onboarding');
    final bioEnabled = await secureStorage.getBiometricCredentials() == 'true';
    await secureStorage.clearAll(keepBiometricSession: bioEnabled);
    
    final prefs = getIt<SharedPreferences>();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    if (mounted) {
      if (!hasSeenOnboarding) {
        context.go('/onboarding');
      } else {
        context.read<AuthCubit>().setUnauthenticated();
      }
    }
    debugPrint('[splash] _checkSession end');
  }

  Future<void> _routeBasedOnToken(String token) async {
    debugPrint('[splash] _routeBasedOnToken start');
    Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
    String role = decodedToken['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'] ?? decodedToken['role'] ?? '';
    final target = role.toLowerCase() == 'instructor' ? '/instructor-dashboard' : '/student-home';

    debugPrint('[splash] calling restoreSession...');
    await context.read<AuthCubit>().restoreSession(token);
    if (!mounted) return;
    debugPrint('[splash] restoreSession returned, state is now: ${context.read<AuthCubit>().state}');

    debugPrint('[splash] role=$role -> navigating to $target');
    if (mounted) {
      context.go(target);
      debugPrint('[splash] context.go called');
    } else {
      debugPrint('[splash] widget not mounted, skipping navigation');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 500),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: const Text(
                'REVISIO',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
