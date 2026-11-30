import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../widgets/auth_form.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _isLoading = false;
  String? _error;

  Future<void> _register({
    String? name,
    String? username,
    required String email,
    required String password,
  }) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await AuthService.instance.register(
        name: name ?? '',
        username: username ?? '',
        email: email,
        password: password,
      );
      if (mounted) context.go('/community');
    } catch (e) {
      setState(() => _error = AuthService.instance.mapAuthError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: FoundlyColors.border),
                      ),
                      child: const Icon(Icons.chevron_left, color: FoundlyColors.midnight),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    S.t('create_account_title'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                S.t('create_account_sub'),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: FoundlyColors.mutedText,
                ),
              ),
              const SizedBox(height: 20),
              AuthForm(
                isRegister: true,
                isLoading: _isLoading,
                errorMessage: _error,
                onSubmit: _register,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
