import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/widgets/pressable_scale.dart';
import 'auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  final BiometricService _biometricService = getIt<BiometricService>();
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
  }

  Future<void> _checkBiometric() async {
    final hasCreds = await _biometricService.hasCredentials();
    final isAvailable = await _biometricService.isBiometricAvailable();
    if (hasCreds && isAvailable) {
      if (mounted) setState(() => _biometricEnabled = true);
      _promptBiometric();
    }
  }

  Future<void> _promptBiometric() async {
    final authenticated = await _biometricService.authenticate();
    if (authenticated && mounted) {
      context.read<AuthCubit>().loginWithBiometrics();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        centerTitle: true,
        title: Text('R E V I S I O', style: AppTextStyles.heading3),
        actions: [
          BlocBuilder<ThemeCubit, bool>(
            builder: (context, isDark) {
              return IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              );
            },
          ),
          BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return IconButton(
                icon: const Icon(Icons.language),
                onPressed: () => context.read<LocaleCubit>().toggleLocale(),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) async {
          debugPrint('[login_screen] listener fired with state: $state');
          if (state is AuthFailure) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error)),
            );
          } else if (state is AuthAuthenticatedStudent) {
            debugPrint('[login_screen] AuthAuthenticatedStudent -> saving biometrics');
            await _biometricService.saveCredentials();
            HapticFeedback.lightImpact();
          } else if (state is AuthAuthenticatedInstructor) {
            debugPrint('[login_screen] AuthAuthenticatedInstructor -> saving biometrics');
            await _biometricService.saveCredentials();
            HapticFeedback.lightImpact();
          }
        },
        builder: (context, state) {
          final size = MediaQuery.of(context).size;
          return SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.06, vertical: 24.0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 48,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 32),
                          Text('Welcome back', style: AppTextStyles.heading1),
                          const SizedBox(height: 8),
                          Text('Sign in to continue studying as ${widget.role}', style: AppTextStyles.bodyMedium),
                          SizedBox(height: size.height * 0.04),

                          Text('EMAIL', style: AppTextStyles.bodySmall),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'you@university.edu',
                              prefixIcon: const Icon(Icons.email_outlined),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                          const SizedBox(height: 24),

                          Text('PASSWORD', style: AppTextStyles.bodySmall),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                          const SizedBox(height: 16),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => context.push('/forgot-password'),
                              child: const Text('Forgot password?'),
                            ),
                          ),
                          
                          const Spacer(),
                          const SizedBox(height: 16),

                          PressableScale(
                            child: ElevatedButton(
                              onPressed: state is AuthLoading ? null : () {
                                context.read<AuthCubit>().login(
                                  _emailController.text.trim(),
                                  _passwordController.text,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: state is AuthLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Text('Sign In', style: AppTextStyles.button.copyWith(color: Colors.white)),
                            ),
                          ),
                          if (_biometricEnabled) ...[
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: state is AuthLoading ? null : _promptBiometric,
                              icon: const Icon(Icons.fingerprint),
                              label: const Text('Sign in with Biometrics'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Don't have an account?"),
                              TextButton(
                                onPressed: () => context.push('/register?role=${widget.role}'),
                                child: const Text('Create one'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}