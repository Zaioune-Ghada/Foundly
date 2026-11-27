import 'package:flutter/material.dart';
import '../../../core/l10n/app_strings.dart';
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
  bool _agreedToRules = true;
  bool _usernameValid = false;

  @override
  void initState() {
    super.initState();
    _usernameCtrl.addListener(() {
      final valid = Validators.username(_usernameCtrl.text) == null;
      if (valid != _usernameValid) setState(() => _usernameValid = valid);
    });
  }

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
        SnackBar(content: Text(S.t('agree_rules'))),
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

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: FoundlyColors.midnight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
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
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (widget.isRegister) ...[
            _fieldLabel(S.t('full_name')),
            TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'Maria Ines Raheb',
                prefixIcon: Icon(Icons.person_outline, size: 20, color: FoundlyColors.mutedText),
              ),
              validator: (v) => Validators.requiredField(v, S.t('full_name')),
            ),
            const SizedBox(height: 14),
            _fieldLabel(S.t('username')),
            TextFormField(
              controller: _usernameCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'maria.r',
                prefixIcon: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Text(
                    '@',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: _usernameValid
                    ? const Icon(Icons.check, color: FoundlyColors.success, size: 20)
                    : null,
              ),
              validator: Validators.username,
            ),
            const SizedBox(height: 14),
          ],
          _fieldLabel(S.t('email')),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: 'maria@ensia.edu.dz',
              prefixIcon: Icon(
                widget.isRegister ? Icons.alternate_email : Icons.person_outline,
                size: 20,
                color: FoundlyColors.mutedText,
              ),
            ),
            validator: Validators.email,
          ),
          const SizedBox(height: 14),
          _fieldLabel(S.t('password')),
          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleSubmit(),
            decoration: InputDecoration(
              hintText: '••••••••••',
              helperText: widget.isRegister ? S.t('pw_helper') : null,
              helperStyle: const TextStyle(color: FoundlyColors.mutedText, fontSize: 11),
              prefixIcon: const Icon(Icons.lock_outline, size: 20, color: FoundlyColors.mutedText),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 20,
                  color: FoundlyColors.mutedText,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: Validators.password,
          ),
          if (!widget.isRegister) ...[
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password reset link sent to your email.')),
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  foregroundColor: FoundlyColors.electric,
                ),
                child: Text(
                  S.t('forgot_pw'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
          if (widget.isRegister) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _agreedToRules,
                    activeColor: FoundlyColors.electric,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    onChanged: (val) => setState(() => _agreedToRules = val ?? false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _agreedToRules = !_agreedToRules),
                    child: Text(
                      S.t('agree_rules'),
                      style: const TextStyle(fontSize: 11.5, color: FoundlyColors.midnight),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          AppButton(
            label: widget.isRegister ? S.t('create_account_title') : S.t('sign_in'),
            isLoading: widget.isLoading,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }
}
