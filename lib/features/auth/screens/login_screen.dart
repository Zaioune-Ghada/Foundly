import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
      if (mounted) context.go('/profile');
    } catch (e) {
      setState(() => _error = AuthService.instance.mapAuthError(e));
    } catch (_) {
      setState(() => _error = 'Unexpected error occurred. Please try again.');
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
                child: TextButton.icon(
                  onPressed: () => context.go('/language'),
                  icon: const Icon(Icons.language, size: 18),
                  label: const Text('AR · FR · EN'),
                ),
              ),
              Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 64,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Welcome back',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: FoundlyColors.midnight,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sign in to manage your tags and chats.',
                style: TextStyle(
                  fontSize: 13,
                  color: FoundlyColors.mutedText,
                ),
              ),
              const SizedBox(height: 24),
              AuthForm(
                isRegister: false,
                isLoading: _isLoading,
                errorMessage: _error,
                onSubmit: _login,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Create an account',
                isSecondary: true,
                onPressed: () => context.push('/register'),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: FoundlyColors.mist,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.qr_code_scanner, color: FoundlyColors.electric, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Found something? You don\'t need an account—just scan the tag with your phone camera.',
                        style: TextStyle(
                          fontSize: 12,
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
