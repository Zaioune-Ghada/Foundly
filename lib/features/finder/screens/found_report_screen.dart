import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/widgets/foundly_map.dart';
import '../models/found_report.dart';
import '../services/finder_service.dart';
import 'finder_chat_screen.dart';

class FoundReportScreen extends StatefulWidget {
  final PublicFoundItem item;

  const FoundReportScreen({
    super.key,
    required this.item,
  });

  @override
  State<FoundReportScreen> createState() => _FoundReportScreenState();
}

class _FoundReportScreenState extends State<FoundReportScreen> {
  final _locationController = TextEditingController();
  final _messageController = TextEditingController();

  bool _submitting = false;
  bool _locating = false;
  FoundlyLocation? _pinned;

  static const blue = Color(0xFF2F6BFF);

  Future<void> _useMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    final location = await LocationService.instance.current();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (location != null) _pinned = location;
    });
    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('scan_location_error'))),
      );
    }
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);

    final report = FoundReport(
      tagId: widget.item.tagId,
      location: _locationController.text.trim().isEmpty
          ? null
          : _locationController.text.trim(),
      latitude: _pinned?.latitude,
      longitude: _pinned?.longitude,
      accuracy: _pinned?.accuracy,
      message: _messageController.text.trim(),
    );

    final service = FinderService();

    try {
      await service.submitFoundReport(report);
      AnalyticsService.instance.log('finder_report_sent');

      final chatId = await service.openChat(
        item: widget.item,
        firstMessage: report.message,
        location: report.location,
        latitude: report.latitude,
        longitude: report.longitude,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FinderChatScreen(
            item: widget.item,
            chatId: chatId,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F7FF),
        elevation: 0,
        title: const Text(
          'Where did you find it?',
          style: TextStyle(color: Color(0xFF1B2A49)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1B2A49)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on, color: blue, size: 36),
                      const SizedBox(height: 12),
                      Text(
                        'Help the owner find ${widget.item.name}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B2A49),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sharing the location is optional. '
                        'You can leave it blank and continue.',
                        style: TextStyle(color: Colors.black54, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Where did you find it?',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Near the university entrance',
                    prefixIcon: const Icon(Icons.place_outlined),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _locating ? null : _useMyLocation,
                  icon: _locating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, size: 18),
                  label: Text(S.t('scan_location_share')),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: blue,
                    minimumSize: const Size.fromHeight(46),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                if (_pinned != null) ...[
                  const SizedBox(height: 10),
                  FoundlyMap(
                    latitude: _pinned!.latitude,
                    longitude: _pinned!.longitude,
                    height: 140,
                    zoom: 16,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          S.t('scan_location_saved'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _pinned = null),
                        child: Text(S.t('common_delete')),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                const Text(
                  'Message the owner (optional)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _messageController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Tell the owner what happened...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _submitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Continue to private chat',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'Your contact details are never displayed.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}