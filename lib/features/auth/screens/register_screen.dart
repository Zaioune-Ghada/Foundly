import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
      if (mounted) context.go('/profile');
    } catch (e) {
      setState(() => _error = AuthService.instance.mapAuthError(e));
    } catch (_) {
      setState(() => _error = 'Failed to create account. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Takes under a minute. Your contact details are never shown to finders.',
                style: TextStyle(
                  fontSize: 14,
                  color: FoundlyColors.mutedText,
                ),
              ),
              const SizedBox(height: 24),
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
