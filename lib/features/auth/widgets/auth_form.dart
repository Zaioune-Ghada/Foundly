import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';

class AuthForm extends StatefulWidget {
  final bool isRegister;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function({
    String? name,
    String? username,
    required String email,
    required String password,
  }) onSubmit;

  const AuthForm({
    super.key,
    required this.isRegister,
    required this.isLoading,
    required this.onSubmit,
    this.errorMessage,
  });

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _agreedToRules = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;
    if (widget.isRegister && !_agreedToRules) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the community rules and privacy policy.'),
        ),
      );
      return;
    }

    widget.onSubmit(
      name: widget.isRegister ? _nameCtrl.text : null,
      username: widget.isRegister ? _usernameCtrl.text : null,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: FoundlyColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: FoundlyColors.danger),
              ),
              child: Text(
                widget.errorMessage!,
                style: const TextStyle(
                  color: FoundlyColors.danger,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (widget.isRegister) ...[
            TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name',
                hintText: 'Maria Ines Raheb',
              ),
              validator: (v) => Validators.requiredField(v, 'Full name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _usernameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Username',
                hintText: '@maria.r',
              ),
              validator: Validators.username,
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'maria@ensia.edu.dz',
            ),
            validator: Validators.email,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleSubmit(),
            decoration: InputDecoration(
              labelText: 'Password',
              helperText: widget.isRegister ? 'Use at least 8 characters.' : null,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),
            validator: Validators.password,
          ),
          if (widget.isRegister) ...[
            const SizedBox(height: 10),
            CheckboxListTile(
              value: _agreedToRules,
              onChanged: (val) => setState(() => _agreedToRules = val ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'I agree to the community rules and the privacy policy.',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: 20),
          AppButton(
            label: widget.isRegister ? 'Create account' : 'Sign in',
            isLoading: widget.isLoading,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }
}
