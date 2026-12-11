
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/location_service.dart';
import '../../tags/services/scan_service.dart';
import '../services/finder_service.dart';
import '../widgets/finder_item_card.dart';
import 'found_report_screen.dart';
import 'finder_chat_screen.dart';

class FinderItemScreen extends StatefulWidget {
  final String tagId;

  const FinderItemScreen({
    super.key,
    required this.tagId,
  });

  @override
  State<FinderItemScreen> createState() =>
      _FinderItemScreenState();
}

class _FinderItemScreenState
    extends State<FinderItemScreen> {
  final FinderService _service = FinderService();

  PublicFoundItem? _item;
  bool _loading = true;
  String? _error;
  String? _scanId;
  bool _sharingLocation = false;
  bool _locationShared = false;

  static const Color primaryBlue = Color(0xFF2F6BFF);
  static const Color navy = Color(0xFF1B2A49);

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  Future<void> _loadItem() async {
    try {
      final item = await _service.getPublicItem(
        widget.tagId,
      );

      if (!mounted) return;

      setState(() {
        _item = item;
        _loading = false;

        if (item == null) {
          _error = 'This tag could not be found.';
        }
      });

      AnalyticsService.instance.log('finder_portal_opened', {
        'found': item != null,
      });

      if (item != null) unawaited(_recordScan(item));
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Something went wrong. Please try again.';
      });
    }
  }

  Future<void> _recordScan(PublicFoundItem item) async {
    final id = await ScanService.instance.recordScan(
      tagId: item.tagId,
      ownerId: item.ownerId,
      itemName: item.name,
    );
    if (!mounted || id == null) return;
    setState(() => _scanId = id);
  }

  Future<void> _shareLocation() async {
    if (_sharingLocation) return;
    final scanId = _scanId;
    if (scanId == null) return;

    setState(() => _sharingLocation = true);
    final messenger = ScaffoldMessenger.of(context);
    final location = await LocationService.instance.current();

    if (location == null) {
      if (mounted) setState(() => _sharingLocation = false);
      messenger.showSnackBar(
        SnackBar(content: Text(S.t('scan_location_error'))),
      );
      return;
    }

    final saved = await ScanService.instance.attachLocation(
      scanId,
      location,
      tagId: widget.tagId,
    );
    if (!mounted) return;
    setState(() {
      _sharingLocation = false;
      _locationShared = saved;
    });
    if (saved) {
      messenger.showSnackBar(
        SnackBar(content: Text(S.t('scan_location_saved'))),
      );
    }
  }

  void _openReport() {
    if (_item == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoundReportScreen(
          item: _item!,
        ),
      ),
    );
  }

  void _openChat() {
    if (_item == null) return;
    AnalyticsService.instance.log('finder_contact_started');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FinderChatScreen(
          item: _item!,
        ),
      ),
    );
  }

  Widget _step(
    int number,
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 30,
            width: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 60,
                            color: primaryBlue,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadItem,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 520,
                      ),
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.qr_code_scanner,
                                color: primaryBlue,
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Foundly',
                                  style: TextStyle(
                                    color: navy,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              _languageButton(),
                            ],
                          ),

                          const SizedBox(height: 24),

                          FinderItemCard(item: _item!),

                          if (_item!.allowLocation &&
                              _scanId != null &&
                              !_locationShared) ...[
                            const SizedBox(height: 12),
                            _locationCard(),
                          ],

                          const SizedBox(height: 16),

                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                _step(
                                  1,
                                  'Share where you found ${_item!.name}',
                                  'Optional',
                                ),
                                const Divider(),
                                _step(
                                  2,
                                  'Send a private message',
                                  'Contact the owner safely',
                                ),
                                const Divider(),
                                _step(
                                  3,
                                  'Earn XP',
                                  'When the owner confirms the return',
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: _openReport,
                              icon: const Icon(
                                Icons.location_on_outlined,
                              ),
                              label: const Text(
                                'I found this item',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          SizedBox(
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: _openChat,
                              icon: const Icon(
                                Icons.chat_outlined,
                              ),
                              label: const Text(
                                'Just message the owner',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: navy,
                                side: const BorderSide(
                                  color: Colors.black12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          const Center(
                            child: Text(
                              'No app. No account. Takes 30 seconds.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _locationCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDDE7FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.near_me_outlined,
                  color: primaryBlue,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  S.t('scan_location_title'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: navy,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            S.t('scan_location_sub'),
            style: const TextStyle(
              color: Colors.black54,
              height: 1.4,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() => _locationShared = true),
                child: Text(S.t('scan_location_later')),
              ),
              const SizedBox(width: 4),
              ElevatedButton.icon(
                onPressed: _sharingLocation ? null : _shareLocation,
                icon: _sharingLocation
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.my_location, size: 16),
                label: Text(S.t('scan_location_share')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _languageButton() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Text(
        'AR · FR',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
