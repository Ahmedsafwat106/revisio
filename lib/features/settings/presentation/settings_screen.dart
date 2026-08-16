import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/dependency_injection/injection.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BiometricService _biometricService = getIt<BiometricService>();
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricStatus();
  }

  Future<void> _checkBiometricStatus() async {
    final enabled = await _biometricService.hasCredentials();
    if (mounted) {
      setState(() => _biometricEnabled = enabled);
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      final authenticated = await _biometricService.authenticate();
      if (authenticated) {
        await _biometricService.saveCredentials();
        setState(() => _biometricEnabled = true);
        HapticFeedback.lightImpact();
      }
    } else {
      await _biometricService.clearCredentials();
      setState(() => _biometricEnabled = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: const BackButton(),
      ),
      body: ListView(
        children: [
          BlocBuilder<ThemeCubit, bool>(
            builder: (context, isDark) {
              return SwitchListTile(
                title: Text('Dark Mode', style: AppTextStyles.bodyLarge),
                value: isDark,
                onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
              );
            },
          ),
          const Divider(),
          BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              final isArabic = locale.languageCode == 'ar';
              return SwitchListTile(
                title: Text('Arabic Language', style: AppTextStyles.bodyLarge),
                value: isArabic,
                onChanged: (_) => context.read<LocaleCubit>().toggleLocale(),
              );
            },
          ),
          const Divider(),
          SwitchListTile(
            title: Text('Enable Biometric Login', style: AppTextStyles.bodyLarge),
            value: _biometricEnabled,
            onChanged: _toggleBiometric,
          ),
        ],
      ),
    );
  }
}
