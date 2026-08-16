import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/pressable_scale.dart';
import 'auth_cubit.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error)));
          } else if (state is AuthSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));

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
                          Text('Forgot password?', style: AppTextStyles.heading2),
                          const SizedBox(height: 8),
                          Text(
                            "No worries! Enter your email and we'll send you instructions to reset it.",
                            style: AppTextStyles.bodyMedium,
                          ),
                          SizedBox(height: size.height * 0.04),
                          
                          Text('EMAIL', style: AppTextStyles.bodySmall),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              hintText: 'you@university.edu',
                              prefixIcon: const Icon(Icons.email_outlined),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                          SizedBox(height: size.height * 0.04),
                          
                          PressableScale(
                            child: ElevatedButton(
                              onPressed: state is AuthLoading ? null : () {
                                context.read<AuthCubit>().forgetPassword(_emailController.text);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: state is AuthLoading 
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Text('Send reset link', style: AppTextStyles.button.copyWith(color: Colors.white)),
                            ),
                          ),
                          
                          const Spacer(),
                          const SizedBox(height: 24),
                          
                          Center(
                            child: TextButton.icon(
                              icon: const Icon(Icons.arrow_back, size: 16),
                              label: const Text('Back to login'),
                              onPressed: () => context.pop(),
                            ),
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
