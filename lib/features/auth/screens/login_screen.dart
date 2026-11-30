import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../services/auth_service.dart';
import '../widgets/auth_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  String? _error;

  Future<void> _login({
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
      await AuthService.instance.signIn(email: email, password: password);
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
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: InkWell(
                  onTap: () => context.push('/language'),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: FoundlyColors.border),
                    ),
                    child: const Text(
                      'ع · FR · EN',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FoundlyColors.midnight,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 76,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                S.t('welcome_back'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: FoundlyColors.midnight,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                S.t('sign_in_sub'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: FoundlyColors.mutedText,
                ),
              ),
              const SizedBox(height: 22),
              AuthForm(
                isRegister: false,
                isLoading: _isLoading,
                errorMessage: _error,
                onSubmit: _login,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(child: Divider(color: FoundlyColors.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      S.t('or'),
                      style: const TextStyle(fontSize: 12, color: FoundlyColors.mutedText),
                    ),
                  ),
                  const Expanded(child: Divider(color: FoundlyColors.border)),
                ],
              ),
              const SizedBox(height: 14),
              AppButton(
                label: S.t('create_account'),
                isSecondary: true,
                onPressed: () => context.push('/register'),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: FoundlyColors.mist,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: FoundlyColors.electric, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        S.t('finder_hint'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: FoundlyColors.midnight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
