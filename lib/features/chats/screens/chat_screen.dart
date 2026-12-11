import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/image_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/supabase_storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/foundly_map.dart';
import '../models/chat.dart';
import '../services/chat_service.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;

  const ChatScreen({super.key, required this.chatId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const Color blue = FoundlyColors.electric;
  static const Color navy = FoundlyColors.midnight;
  static const Color background = FoundlyColors.ice;

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatService _service = ChatService.instance;

  int _lastCount = 0;
  Future<String?>? _contactFuture;
  bool _giveUp = false;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.screen('chat');
    AnalyticsService.instance.log('chat_opened');
    _service.openChat(widget.chatId);
    _service.markAsRead(widget.chatId);
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _giveUp = true);
    });
  }

  @override
  void dispose() {
    _service.closeChat(widget.chatId);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      if (animate) {
        _scrollController.animateTo(
          max,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(max);
      }
    });
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _run(Future<void> Function() action, {String? success}) async {
    try {
      await action();
      if (success != null) _snack(success);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    _run(() => _service.sendMessage(widget.chatId, text));
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _service,
      builder: (context, _) {
        final chat = _service.getChatById(widget.chatId);

        if (chat == null) {
          final waiting = !_giveUp || _service.loading;
          return Scaffold(
            backgroundColor: background,
            appBar: AppBar(
              backgroundColor: background,
              elevation: 0,
              iconTheme: const IconThemeData(color: navy),
            ),
            body: Center(
              child: waiting
                  ? const CircularProgressIndicator()
                  : const Text('Conversation not found'),
            ),
          );
        }

        if (chat.messages.length != _lastCount) {
          final first = _lastCount == 0;
          _lastCount = chat.messages.length;
          _scrollToEnd(animate: !first);
        }

        if (chat.unreadCount > 0) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _service.markAsRead(chat.id),
          );
        }

        if (chat.otherSharedContact && _contactFuture == null) {
          _contactFuture = _service.getOtherContact(chat);
        }

        return Scaffold(
          backgroundColor: background,
          appBar: _appBar(chat),
          body: Column(
            children: [
              _scanAlert(chat),
              if (chat.hasLocation)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _locationCard(chat),
                ),
              _privacyIndicator(chat),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: chat.messages.length,
                  itemBuilder: (context, i) =>
                      MessageBubble(message: chat.messages[i]),
                ),
              ),
              _actions(chat),
              if (!chat.returned) _input(chat),
            ],
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------ app bar

  PreferredSizeWidget _appBar(Chat chat) {
    final sub = chat.tagId.isEmpty
        ? 'Re: ${chat.itemName}'
        : 'Re: ${chat.itemName} · ${chat.tagId}';

    return AppBar(
      backgroundColor: background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: navy, size: 18),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: FoundlyColors.mist,
            child: Icon(Icons.lock_outline, color: blue, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chat.headerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: navy,
                  ),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: FoundlyColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.flag_outlined, color: navy),
          onPressed: () => _showReportDialog(chat),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ sections

  Widget _scanAlert(Chat chat) {
    String text;
    if (chat.role == 'Owner') {
      final where =
          chat.locationText.isEmpty ? '' : ' near ${chat.locationText}';
      final when = chat.scannedAt == null
          ? ''
          : ' at ${_clock(chat.scannedAt!)}';
      text = 'Your tag was scanned$where$when. The finder contacted you.';
    } else {
      text = 'You are chatting with the owner of a found item.';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF2D8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFFB77913), size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1.4,
                  color: Color(0xFF795515),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _privacyIndicator(Chat chat) {
    final shared = chat.otherSharedContact;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                shared ? Icons.lock_open_outlined : Icons.lock_outline,
                size: 12,
                color: FoundlyColors.mutedText,
              ),
              const SizedBox(width: 5),
              Text(
                shared ? 'Contact shared' : 'Contact details are hidden',
                style: TextStyle(fontSize: 9.5, color: Colors.grey.shade600),
              ),
            ],
          ),
          if (shared && _contactFuture != null)
            FutureBuilder<String?>(
              future: _contactFuture,
              builder: (context, snap) {
                final phone = snap.data;
                if (phone == null || phone.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2F8EF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 14,
                          color: FoundlyColors.success,
                        ),
                        const SizedBox(width: 6),
                        SelectableText(
                          phone,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _locationCard(Chat chat) {
    if (!chat.hasMapLocation) {
      return Container(
        height: 130,
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: FoundlyColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: FoundlyColors.mist,
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      size: 70,
                      color: Color(0xFFB6D5F5),
                    ),
                    Icon(Icons.location_on, color: blue, size: 40),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: blue,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Approximate location · ${chat.locationText}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, color: navy),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: FoundlyColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          FoundlyMap(
            latitude: chat.latitude!,
            longitude: chat.longitude!,
            height: 140,
            zoom: 16,
            borderRadius: BorderRadius.zero,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 8, 4),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, color: blue, size: 14),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    chat.locationText.isEmpty
                        ? S.t('chat_location_shared')
                        : chat.locationText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: navy),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => LocationService.instance.openDirections(
                    chat.latitude!,
                    chat.longitude!,
                  ),
                  icon: const Icon(Icons.directions_outlined, size: 14),
                  label: Text(
                    S.t('chat_directions'),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: blue,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions(Chat chat) {
    if (chat.returned) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFE2F8EF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified_outlined,
                  size: 14, color: FoundlyColors.success),
              SizedBox(width: 6),
              Text(
                'Item returned · conversation closed',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: FoundlyColors.success,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isFinder = chat.role == 'Finder';
    final bool returnEnabled =
        isFinder ? !chat.returnRequested : chat.returnRequested;
    final String returnLabel = isFinder
        ? (chat.returnRequested ? 'Waiting for owner' : 'Mark as returned')
        : 'Confirm return';

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          if (!chat.iSharedContact && chat.otherUid.isNotEmpty)
            _actionButton(
              icon: Icons.share_outlined,
              label: 'Share my contact',
              color: FoundlyColors.mist,
              textColor: blue,
              onTap: () => _showShareContactDialog(chat),
            ),
          _actionButton(
            icon: Icons.check_circle_outline,
            label: returnLabel,
            color: returnEnabled
                ? const Color(0xFFE2F8EF)
                : const Color(0xFFEDF1F7),
            textColor: returnEnabled
                ? FoundlyColors.success
                : const Color(0xFF94A3B8),
            onTap: () {
              if (!returnEnabled) {
                _snack(
                  isFinder
                      ? 'The owner has been notified to confirm.'
                      : 'Waiting for the finder to mark the item as returned.',
                );
              } else if (isFinder) {
                _confirmRequestReturn(chat);
              } else {
                _confirmReturn(chat);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _input(Chat chat) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5EAF3))),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.attach_file, color: Color(0xFF64748B)),
              onPressed: () => _openAttachmentSheet(chat),
            ),
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Type a private message...',
                  hintStyle: const TextStyle(fontSize: 11),
                  filled: true,
                  fillColor: background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: blue,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: _sendMessage,
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.send, color: Colors.white, size: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _clock(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  // ------------------------------------------------------------ dialogs

  Future<bool> _confirm({
    required String title,
    required String body,
    required String confirmLabel,
  }) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return res == true;
  }

  Future<void> _confirmRequestReturn(Chat chat) async {
    final reward = chat.finderAnonymous
        ? 'Create an account to earn XP for returns.'
        : 'Once they do, you earn ${ChatService.rewardXp} XP.';
    final ok = await _confirm(
      title: 'Mark item as returned?',
      body: 'The owner will be asked to confirm. $reward',
      confirmLabel: 'Confirm',
    );
    if (!ok) return;
    await _run(
      () => _service.requestReturn(chat.id),
      success: 'Request sent. Waiting for the owner.',
    );
  }

  Future<void> _confirmReturn(Chat chat) async {
    final reward = chat.finderAnonymous
        ? ''
        : ' The finder will receive ${ChatService.rewardXp} XP.';
    final ok = await _confirm(
      title: 'Confirm return?',
      body: 'Confirm that you got "${chat.itemName}" back.$reward '
          'This cannot be undone.',
      confirmLabel: 'Confirm',
    );
    if (!ok) return;
    await _run(
      () => _service.confirmReturn(chat.id),
      success: 'Return confirmed.',
    );
  }

  Future<void> _showShareContactDialog(Chat chat) async {
    final controller = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Share my contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Your phone number will be visible to the other person in '
              'this chat only.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Share'),
          ),
        ],
      ),
    );

    final value = controller.text.trim();
    controller.dispose();
    if (ok != true) return;
    if (value.isEmpty) {
      _snack('Enter a phone number first.');
      return;
    }
    await _run(
      () => _service.shareContact(chat.id, value),
      success: 'Contact shared.',
    );
  }

  Future<void> _openAttachmentSheet(Chat chat) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_outlined, color: blue),
              title: Text(S.t('chat_attach_photo')),
              onTap: () => Navigator.pop(ctx, 'photo'),
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined, color: blue),
              title: Text(S.t('chat_attach_location')),
              onTap: () => Navigator.pop(ctx, 'location'),
            ),
          ],
        ),
      ),
    );
    if (choice == 'photo') {
      await _attachPhoto();
    } else if (choice == 'location') {
      await _attachLocation(chat);
    }
  }

  Future<void> _attachPhoto() async {
    final bytes = await ImageService.pickFromSheet(context);
    if (bytes == null || !mounted) return;
    await _run(() async {
      final path = await SupabaseStorageService.instance.uploadFile(
        bytes,
        'chat_${DateTime.now().millisecondsSinceEpoch}.jpg',
        contentType: 'image/jpeg',
      );
      await _service.sendImage(widget.chatId, path);
    }, success: S.t('chat_photo_sent'));
  }

  Future<void> _attachLocation(Chat chat) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('chat_location_title')),
        content: Text(S.t('chat_location_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.t('common_cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.t('chat_location_attach')),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final location = await LocationService.instance.current();
    if (!mounted) return;
    if (location == null) {
      _snack(S.t('scan_location_error'));
      return;
    }
    await _run(
      () => _service.shareLocation(chat.id, location),
      success: S.t('chat_location_shared'),
    );
  }

  Future<void> _showReportDialog(Chat chat) async {
    final controller = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report this conversation'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'What went wrong? (spam, harassment, scam...)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Report'),
          ),
        ],
      ),
    );

    final reason = controller.text.trim();
    controller.dispose();
    if (ok != true) return;
    await _run(
      () => _service.reportChat(
        chat.id,
        reason.isEmpty ? 'No reason given' : reason,
      ),
      success: 'Report sent. Thank you.',
    );
  }
}