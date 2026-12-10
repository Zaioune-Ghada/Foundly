import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/scan_cubit.dart';
import '../services/tag_service.dart';

/// Step 1 of the link flow. It offers two clear choices:
///  * link a new tag you bought, or
///  * scan a tag you found as a finder and contact the owner.
class ScanToLinkScreen extends StatefulWidget {
  final ScanMode initialMode;

  const ScanToLinkScreen({super.key, this.initialMode = ScanMode.linkTag});

  @override
  State<ScanToLinkScreen> createState() => _ScanToLinkScreenState();
}

class _ScanToLinkScreenState extends State<ScanToLinkScreen>
    with SingleTickerProviderStateMixin {
  static const Color _navy = Color(0xFF0D1B3E);

  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
  );

  late final ScanCubit _cubit = ScanCubit(initialMode: widget.initialMode);

  late final AnimationController _laser = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  bool _handled = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _laser.dispose();
    _cubit.close();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
      if (!mounted) return;
      setState(() => _torchOn = !_torchOn);
    } catch (_) {
      // Device without a torch: nothing to toggle.
    }
  }

  Future<void> _setMode(ScanMode mode) async {
    if (_cubit.state.mode == mode) return;
    _cubit.setMode(mode);
    _handled = false;
    try {
      await _controller.start();
    } catch (_) {
      // Camera may be unavailable; manual entry still works.
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled) return;

    final raw = capture.barcodes.isEmpty
        ? null
        : capture.barcodes.first.rawValue;
    if (raw == null) return;

    await _handleRaw(raw);
  }

  Future<void> _handleRaw(String raw) async {
    if (_handled) return;
    _handled = true;
    try {
      await _controller.stop();
    } catch (_) {
      // Already stopped.
    }

    final mode = _cubit.state.mode == ScanMode.findTag ? 'finder' : 'owner';
    final result = await _cubit.resolve(raw);
    AnalyticsService.instance.log(
      result.isInvalid ? 'tag_scan_failed' : 'tag_scanned',
      {
        'mode': mode,
        'outcome': switch (result.outcome) {
          ScanOutcome.openTag => 'open_tag',
          ScanOutcome.createTag => 'create_tag',
          ScanOutcome.finderPortal => 'finder_portal',
          ScanOutcome.invalid => 'invalid',
        },
      },
    );
    if (!mounted) return;

    if (result.isInvalid) {
      _handled = false;
      try {
        await _controller.start();
      } catch (_) {
        // Keep manual entry available.
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('scan_invalid'))),
      );
      return;
    }

    switch (result.outcome) {
      case ScanOutcome.finderPortal:
        context.pushReplacement('/t/${result.tagId}');
        break;
      case ScanOutcome.openTag:
        context.pushReplacement('/tags/${result.tagId}');
        break;
      case ScanOutcome.createTag:
        context.pushReplacement('/tags/create?code=${result.tagId}');
        break;
      case ScanOutcome.invalid:
        _handled = false;
        break;
    }
  }

  Future<void> _enterCodeManually() async {
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => const _ManualCodeDialog(),
    );

    if (code == null || !mounted) return;
    await _handleRaw(code);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScanCubit, ScanState>(
      bloc: _cubit,
      builder: (context, state) {
        final isFinder = state.mode == ScanMode.findTag;
        return Scaffold(
          backgroundColor: _navy,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                    child: Column(
                      children: [
                        _topBar(),
                        const Spacer(),
                        _viewfinder(),
                        const Spacer(),
                        Text(
                          isFinder
                              ? S.t('scan_align_finder')
                              : S.t('scan_align'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
              _bottomSheet(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        _RoundIconButton(icon: Icons.close, onTap: () => context.pop()),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            S.t('scan_step'),
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: Colors.white,
            ),
          ),
        ),
        const Spacer(),
        _RoundIconButton(
          icon: _torchOn ? Icons.flashlight_on : Icons.flashlight_on_outlined,
          onTap: _toggleTorch,
        ),
      ],
    );
  }

  Widget _viewfinder() {
    return SizedBox(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: MobileScanner(
                controller: _controller,
                fit: BoxFit.cover,
                onDetect: _onDetect,
                errorBuilder: (context, _) => Container(
                  color: Colors.white.withValues(alpha: 0.06),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.no_photography_outlined,
                        color: Colors.white54,
                        size: 30,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        S.t('scan_camera_error'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.4,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _CornerFramePainter()),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _laser,
                builder: (context, _) => Align(
                  alignment: Alignment(0, -0.8 + (1.6 * _laser.value)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: LinearGradient(
                          colors: [
                            FoundlyColors.sky.withValues(alpha: 0.0),
                            FoundlyColors.sky,
                            FoundlyColors.sky.withValues(alpha: 0.0),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: FoundlyColors.sky.withValues(alpha: 0.65),
                            blurRadius: 14,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomSheet(BuildContext context, ScanState state) {
    final isFinder = state.mode == ScanMode.findTag;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: FoundlyColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            _modeSelector(state.mode),
            const SizedBox(height: 18),
            Text(
              isFinder ? S.t('scan_find_title') : S.t('scan_title'),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: FoundlyColors.midnight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isFinder ? S.t('scan_find_subtitle') : S.t('scan_subtitle'),
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: FoundlyColors.mutedText,
              ),
            ),
            if (state.resolving) ...[
              const SizedBox(height: 14),
              const LinearProgressIndicator(minHeight: 3),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: _enterCodeManually,
                icon: const Icon(Icons.edit_outlined, size: 19),
                label: Text(
                  isFinder
                      ? S.t('scan_enter_manual_finder')
                      : S.t('scan_enter_manual'),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: FoundlyColors.mist,
                  foregroundColor: FoundlyColors.midnight,
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                isFinder ? S.t('scan_helper_finder') : S.t('scan_helper'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: FoundlyColors.mutedText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeSelector(ScanMode mode) {
    return Row(
      children: [
        Expanded(
          child: _ModeCard(
            icon: Icons.add_circle_outline,
            label: S.t('scan_mode_link'),
            subtitle: S.t('scan_mode_link_sub'),
            selected: mode == ScanMode.linkTag,
            onTap: () => _setMode(ScanMode.linkTag),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ModeCard(
            icon: Icons.travel_explore,
            label: S.t('scan_mode_find'),
            subtitle: S.t('scan_mode_find_sub'),
            selected: mode == ScanMode.findTag,
            onTap: () => _setMode(ScanMode.findTag),
          ),
        ),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? FoundlyColors.mist : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? FoundlyColors.electric : FoundlyColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected
                  ? FoundlyColors.electric
                  : FoundlyColors.mutedText,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: FoundlyColors.midnight,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1.35,
                color: FoundlyColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  State<_RoundIconButton> createState() => _RoundIconButtonState();
}

class _RoundIconButtonState extends State<_RoundIconButton> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(widget.icon, size: 20, color: Colors.white),
      ),
    );
  }
}

class _ManualCodeDialog extends StatefulWidget {
  const _ManualCodeDialog();

  @override
  State<_ManualCodeDialog> createState() => _ManualCodeDialogState();
}

class _ManualCodeDialogState extends State<_ManualCodeDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) return;
    Navigator.of(context).pop(TagService.normaliseCode(raw));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        S.t('scan_code_label'),
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: S.t('scan_code_hint'),
              prefixIcon: const Icon(Icons.qr_code_2, size: 20),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            S.t('scan_helper'),
            style: const TextStyle(
              fontSize: 11,
              color: FoundlyColors.mutedText,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(S.t('common_cancel')),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: FoundlyColors.electric,
            minimumSize: const Size(0, 40),
          ),
          child: Text(S.t('scan_continue')),
        ),
      ],
    );
  }
}

class _CornerFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    const inset = 2.0;
    const arm = 34.0;
    const radius = 14.0;

    final left = inset;
    final top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;

    canvas.drawPath(
      Path()
        ..moveTo(left, top + arm)
        ..lineTo(left, top + radius)
        ..quadraticBezierTo(left, top, left + radius, top)
        ..lineTo(left + arm, top),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(right - arm, top)
        ..lineTo(right - radius, top)
        ..quadraticBezierTo(right, top, right, top + radius)
        ..lineTo(right, top + arm),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - arm)
        ..lineTo(left, bottom - radius)
        ..quadraticBezierTo(left, bottom, left + radius, bottom)
        ..lineTo(left + arm, bottom),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(right - arm, bottom)
        ..lineTo(right - radius, bottom)
        ..quadraticBezierTo(right, bottom, right, bottom - radius)
        ..lineTo(right, bottom - arm),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerFramePainter oldDelegate) => false;
}
