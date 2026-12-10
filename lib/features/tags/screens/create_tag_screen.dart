import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'dart:typed_data';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/photo_picker.dart';
import '../../auth/services/auth_service.dart';
import '../models/tag_enums.dart';
import '../services/tag_service.dart';

/// Step 2 of the link flow: the item details attached to a tag code.
class CreateTagScreen extends StatefulWidget {
  final String? initialCode;
  const CreateTagScreen({super.key, this.initialCode});

  @override
  State<CreateTagScreen> createState() => _CreateTagScreenState();
}

class _CreateTagScreenState extends State<CreateTagScreen> {
  late final TextEditingController _codeController = TextEditingController(
    text: widget.initialCode ?? '',
  );
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  TagCategory _category = TagCategory.phones;
  List<Uint8List> _photos = [];
  bool _allowLocation = true;
  bool _showFirstName = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = S.t('common_required'));
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final ownerId = AuthService.instance.currentUserId ?? 'usr_demo_01';

    try {
      await TagService.instance.createTag(
        ownerId: ownerId,
        itemName: name,
        category: _category,
        messageToFinder: _messageController.text.trim(),
        tagCode: _codeController.text.trim(),
        photoBytes: _photos.isEmpty || _photos.first.isEmpty
            ? null
            : Uint8List.fromList(_photos.first),
        allowLocation: _allowLocation,
        showFirstName: _showFirstName,
      );

      if (!mounted) return;
      AnalyticsService.instance.log('tag_created', {
        'category': _category.name,
      });
      messenger.showSnackBar(SnackBar(content: Text(S.t('tag_created'))));
      router.pop();
    } on StateError {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = S.t('tag_code_taken');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = S.t('common_error');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: AppBar(
        backgroundColor: FoundlyColors.ice,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.chevron_left, size: 26),
        ),
        title: Text(
          S.t('tag_new_title'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: FoundlyColors.midnight,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: FoundlyColors.mist,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                S.t('tag_step2'),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: FoundlyColors.electric,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            S.t('tag_code_optional'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: FoundlyColors.midnight,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: S.t('tag_code_hint'),
              prefixIcon: const Icon(Icons.qr_code_2, size: 20),
            ),
          ),
          const SizedBox(height: 18),
          _sectionLabel(S.t('tag_what')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TagCategory.values.map((category) {
              final selected = category == _category;
              return ChoiceChip(
                selected: selected,
                onSelected: (_) => setState(() => _category = category),
                avatar: Icon(
                  category.icon,
                  size: 17,
                  color: selected ? Colors.white : FoundlyColors.midnight,
                ),
                label: Text(S.t(category.labelKey)),
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : FoundlyColors.midnight,
                ),
                selectedColor: FoundlyColors.midnight,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: selected
                      ? FoundlyColors.midnight
                      : FoundlyColors.border,
                ),
                showCheckmark: false,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          _fieldLabel(S.t('tag_item_name')),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: S.t('tag_item_name_hint')),
          ),
          const SizedBox(height: 16),
          _fieldLabel(S.t('tag_item_photo')),
          const SizedBox(height: 8),
          PhotoPicker(
            images: _photos,
            maxImages: 1,
            title: S.t('tag_photo_add'),
            subtitle: S.t('tag_photo_sub'),
            onChanged: (images) => setState(() {
              _photos = List<Uint8List>.of(images.where((photo) => photo.isNotEmpty));
            }),
          ),
          const SizedBox(height: 16),
          _fieldLabel(S.t('tag_message')),
          const SizedBox(height: 6),
          TextField(
            controller: _messageController,
            maxLines: 3,
            decoration: InputDecoration(hintText: S.t('tag_message_hint')),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FoundlyColors.mist,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: FoundlyColors.electric,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    S.t('tag_privacy_note'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            value: _allowLocation,
            onChanged: (value) => setState(() => _allowLocation = value),
            contentPadding: EdgeInsets.zero,
            activeThumbColor: Colors.white,
            activeTrackColor: FoundlyColors.electric,
            title: Text(
              S.t('tag_allow_location'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              S.t('tag_allow_location_sub'),
              style: const TextStyle(
                fontSize: 11.5,
                color: FoundlyColors.mutedText,
              ),
            ),
          ),
          SwitchListTile(
            value: _showFirstName,
            onChanged: (value) => setState(() => _showFirstName = value),
            contentPadding: EdgeInsets.zero,
            activeThumbColor: Colors.white,
            activeTrackColor: FoundlyColors.electric,
            title: Text(
              S.t('tag_show_name'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              S.t('tag_show_name_sub'),
              style: const TextStyle(
                fontSize: 11.5,
                color: FoundlyColors.mutedText,
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: FoundlyColors.danger,
              ),
            ),
          ],
          const SizedBox(height: 14),
          AppButton(
            label: S.t('tag_link'),
            isLoading: _saving,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 9.5,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.2,
      color: FoundlyColors.mutedText,
    ),
  );

  Widget _fieldLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: FoundlyColors.midnight,
    ),
  );
}
