import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/image_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/user_avatar.dart';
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
  Uint8List? _photoBytes;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService.instance.currentUser;
    _nameCtrl.text = user?.name ?? 'Maria Ines Raheb';
    _usernameCtrl.text = user?.username ?? '@maria.r';
  }

  Future<void> _pickPhoto() async {
    final bytes = await ImageService.pickFromSheet(context);
    if (bytes == null || !mounted) return;
    setState(() => _photoBytes = bytes);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = AuthService.instance.currentUserId;
    if (userId == null) {
      context.pop();
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ProfileService.instance.updateProfile(
        userId: userId,
        name: _nameCtrl.text,
        username: _usernameCtrl.text,
        photoBytes: _photoBytes,
      );
      if (mounted) context.pop();
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(S.t('common_error'))));
      }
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
    final user = AuthService.instance.currentUser;

    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: AppBar(
        backgroundColor: FoundlyColors.ice,
        elevation: 0,
        centerTitle: false,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 14,
            top: 8,
            bottom: 8,
          ),
          child: InkWell(
            onTap: () => context.pop(),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: FoundlyColors.border),
              ),
              child: const Icon(
                Icons.chevron_left,
                color: FoundlyColors.midnight,
              ),
            ),
          ),
        ),
        title: Text(
          S.t('edit_profile'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: FoundlyColors.midnight,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Stack(
                  children: [
                    if (_photoBytes != null)
                      ClipOval(
                        child: Image.memory(
                          _photoBytes!,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      UserAvatar(path: user?.photoPath, radius: 48),
                    PositionedDirectional(
                      end: 0,
                      bottom: 0,
                      child: InkWell(
                        onTap: _isSaving ? null : _pickPhoto,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: FoundlyColors.electric,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.photo_camera_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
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
