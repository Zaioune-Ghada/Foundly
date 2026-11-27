import 'package:flutter/material.dart';

class ScanToLinkScreen extends StatefulWidget {
  const ScanToLinkScreen({super.key});

  @override
  State<ScanToLinkScreen> createState() => _ScanToLinkScreenState();
}

class _ScanToLinkScreenState extends State<ScanToLinkScreen> {
  static const Color navy = Color(0xFF101F4C);
  static const Color deepNavy = Color(0xFF0B1941);
  static const Color blue = Color(0xFF1265FF);
  bool _torchOn = false;
  final _tagController = TextEditingController();

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  void _openManualEntry() {
    _tagController.clear();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter your tag code',
                style: TextStyle(
                  color: navy,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'The tag ID is printed under the QR code.',
                style: TextStyle(color: Color(0xFF66769C), fontSize: 12),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _tagController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'e.g. TAG-MVUAA D6E',
                  filled: true,
                  fillColor: const Color(0xFFF3F6FF),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final code = _tagController.text.trim();
                    if (code.isEmpty) return;
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Tag code entered: $code')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: deepNavy,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF101D45), Color(0xFF172B5D)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _RoundButton(
                        icon: Icons.close,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'STEP 1 OF 2',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .5,
                          ),
                        ),
                      ),
                      _RoundButton(
                        icon: _torchOn ? Icons.flash_on : Icons.flashlight_on,
                        onTap: () => setState(() => _torchOn = !_torchOn),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 220,
                          height: 220,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const SizedBox(
                                width: 170,
                                height: 170,
                                child: CustomPaint(painter: _FakeQrPainter()),
                              ),
                              const _ScannerCorners(),
                              Container(
                                height: 2,
                                width: 170,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4BBAFF).withOpacity(.8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4BBAFF)
                                          .withOpacity(.65),
                                      blurRadius: 13,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Align the QR code inside the frame',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _torchOn ? 'Torch enabled (preview)' : '',
                          style: const TextStyle(
                            color: Color(0xFFB7C9F5),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCE5F4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Scan your Foundly tag',
                        style: TextStyle(
                          color: navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Point the camera at the QR code on your tag to link it to an item.',
                        style: TextStyle(
                          color: Color(0xFF64749B),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _openManualEntry,
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: const Text(
                            'Enter tag code manually',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE7F1FF),
                            foregroundColor: navy,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Center(
                        child: Text(
                          'The tag ID is printed under the QR, e.g. TAG-MVUAA D6E',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF64749B),
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(.14),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, color: Colors.white, size: 19),
        ),
      ),
    );
  }
}

class _ScannerCorners extends StatelessWidget {
  const _ScannerCorners();

  @override
  Widget build(BuildContext context) {
    const color = Colors.white;
    return SizedBox(
      width: 212,
      height: 212,
      child: CustomPaint(
        painter: _CornersPainter(color: color),
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  final Color color;
  const _CornersPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const length = 28.0;
    const radius = 13.0;

    final paths = <Path>[
      Path()
        ..moveTo(0, length)
        ..lineTo(0, radius)
        ..quadraticBezierTo(0, 0, radius, 0)
        ..lineTo(length, 0),
      Path()
        ..moveTo(size.width - length, 0)
        ..lineTo(size.width - radius, 0)
        ..quadraticBezierTo(size.width, 0, size.width, radius)
        ..lineTo(size.width, length),
      Path()
        ..moveTo(0, size.height - length)
        ..lineTo(0, size.height - radius)
        ..quadraticBezierTo(
          0,
          size.height,
          radius,
          size.height,
        )
        ..lineTo(length, size.height),
      Path()
        ..moveTo(size.width - length, size.height)
        ..lineTo(size.width - radius, size.height)
        ..quadraticBezierTo(
          size.width,
          size.height,
          size.width,
          size.height - radius,
        )
        ..lineTo(size.width, size.height - length),
    ];
    for (final path in paths) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CornersPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _FakeQrPainter extends CustomPainter {
  const _FakeQrPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF8292BC).withOpacity(.48);
    const cells = 21;
    final cell = size.width / cells;

    for (int row = 0; row < cells; row++) {
      for (int col = 0; col < cells; col++) {
        final inFinder = _insideFinder(row, col);
        if (inFinder) {
          final localRow = row < 7 ? row : row > 13 ? row - 14 : row;
          final localCol = col < 7 ? col : col > 13 ? col - 14 : col;
          final border = localRow == 0 ||
              localRow == 6 ||
              localCol == 0 ||
              localCol == 6;
          final center = localRow >= 2 &&
              localRow <= 4 &&
              localCol >= 2 &&
              localCol <= 4;
          if (border || center) {
            canvas.drawRect(
              Rect.fromLTWH(col * cell, row * cell, cell - 1, cell - 1),
              paint,
            );
          }
        } else if (((row * 7 + col * 11 + row * col) % 5) < 2) {
          canvas.drawRect(
            Rect.fromLTWH(col * cell, row * cell, cell - 1, cell - 1),
            paint,
          );
        }
      }
    }
  }

  bool _insideFinder(int row, int col) {
    return (row < 7 && col < 7) ||
        (row < 7 && col >= 14) ||
        (row >= 14 && col < 7);
  }

  @override
  bool shouldRepaint(covariant _FakeQrPainter oldDelegate) => false;
}
