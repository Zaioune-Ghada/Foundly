import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/services/auth_service.dart';
import '../services/profile_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService.instance.currentUser;
    _nameCtrl.text = user?.name ?? 'Maria Ines Raheb';
    _usernameCtrl.text = user?.username ?? '@maria.r';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = AuthService.instance.currentUserId ?? 'usr_demo_01';

    setState(() => _isSaving = true);
    await ProfileService.instance.updateProfile(
      userId: userId,
      name: _nameCtrl.text,
      username: _usernameCtrl.text,
    );
    if (mounted) {
      setState(() => _isSaving = false);
      context.pop();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: AppBar(
        backgroundColor: FoundlyColors.ice,
        elevation: 0,
        centerTitle: false,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 14, top: 8, bottom: 8),
          child: InkWell(
            onTap: () => context.pop(),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: FoundlyColors.border),
              ),
              child: const Icon(Icons.chevron_left, color: FoundlyColors.midnight),
            ),
          ),
        ),
        title: Text(
          S.t('edit_profile'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FoundlyColors.midnight),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: S.t('full_name')),
                validator: (v) => Validators.requiredField(v, S.t('full_name')),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameCtrl,
                decoration: InputDecoration(labelText: S.t('username')),
                validator: Validators.username,
              ),
              const SizedBox(height: 24),
              AppButton(
                label: S.t('save_changes'),
                isLoading: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
