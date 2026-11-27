import 'package:flutter/material.dart';

class PostLostItemScreen extends StatefulWidget {
  const PostLostItemScreen({super.key});

  @override
  State<PostLostItemScreen> createState() => _PostLostItemScreenState();
}

class _PostLostItemScreenState extends State<PostLostItemScreen> {
  static const Color navy = Color(0xFF0B1F6B);
  static const Color blue = Color(0xFF1265FF);
  static const Color pageBg = Color(0xFFF3F6FF);
  static const Color muted = Color(0xFF7180A0);
  static const Color border = Color(0xFFDCE5F4);

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController(text: 'Hydra, Algiers');
  String _category = 'Keys';
  DateTime? _lastSeenDate;
  TimeOfDay? _lastSeenTime;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (!mounted) return;
    setState(() {
      _lastSeenDate = date;
      _lastSeenTime = time ?? TimeOfDay.now();
    });
  }

  void _publish() {
    if (_titleController.text.trim().isEmpty) {
      _showMessage('Please enter a title for your item.');
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      _showMessage('Please add a short description.');
      return;
    }
    _showMessage('Your lost-item report is ready to be submitted.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText = _lastSeenDate == null
        ? 'Today, 9:15'
        : '${_lastSeenDate!.day}/${_lastSeenDate!.month}/${_lastSeenDate!.year} · ${(_lastSeenTime ?? TimeOfDay.now()).format(context)}';

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: pageBg,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new, color: navy, size: 19),
        ),
        title: const Text(
          'Post lost item',
          style: TextStyle(
            color: navy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
              children: [
                const _SectionLabel('CATEGORY'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _categoryChip('Pets', Icons.pets_outlined),
                    _categoryChip('Keys', Icons.key_outlined),
                    _categoryChip('Phones', Icons.smartphone_outlined),
                    _categoryChip('Bags', Icons.backpack_outlined),
                  ],
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () => _showMessage(
                    'Photo selection can be connected with image_picker later.',
                  ),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: const Color(0xFFBBD1FF),
                        width: 1.5,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: blue, size: 22),
                        SizedBox(height: 4),
                        Text(
                          'Add photos',
                          style: TextStyle(
                            color: blue,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Up to 3 · JPG or PNG',
                          style: TextStyle(color: muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const _FieldLabel('Title'),
                const SizedBox(height: 6),
                TextField(
                  controller: _titleController,
                  decoration: _inputDecoration('e.g. Car keys — Toyota fob'),
                ),
                const SizedBox(height: 13),
                const _FieldLabel('Description'),
                const SizedBox(height: 6),
                TextField(
                  controller: _descriptionController,
                  minLines: 2,
                  maxLines: 3,
                  decoration: _inputDecoration(
                    'Describe the item, its color, brand, or other details...',
                  ),
                ),
                const SizedBox(height: 14),
                const _FieldLabel('Last seen'),
                const SizedBox(height: 7),
                InkWell(
                  onTap: () => _showMessage('Map selection can be connected later.'),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    height: 112,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F0F7),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Positioned.fill(child: CustomPaint(painter: _MapPainter())),
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 18),
                            child: Icon(
                              Icons.location_on,
                              color: Color(0xFF103DAA),
                              size: 39,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: TextButton.icon(
                            onPressed: () => _showMessage(
                              'Location permission and GPS can be connected later.',
                            ),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: blue,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                            ),
                            icon: const Icon(Icons.my_location, size: 13),
                            label: const Text(
                              'Use my location',
                              style: TextStyle(fontSize: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _locationController,
                        style: const TextStyle(fontSize: 12, color: navy),
                        decoration: _inputDecoration(
                          'Enter last-seen location',
                          prefix: const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: navy,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _chooseDateTime,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border),
                        ),
                        child: Text(
                          dateText,
                          style: const TextStyle(fontSize: 9, color: muted),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F1FF),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_outline, color: navy, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Your identity stays hidden. Replies arrive in an anonymous chat — don't post phone numbers.",
                          style: TextStyle(
                            color: navy,
                            fontSize: 11,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 49,
                  child: ElevatedButton(
                    onPressed: _publish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Publish report',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryChip(String label, IconData icon) {
    final selected = _category == label;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => setState(() => _category = label),
      avatar: Icon(
        icon,
        size: 14,
        color: selected ? Colors.white : navy,
      ),
      label: Text(label),
      labelStyle: TextStyle(
        color: selected ? Colors.white : navy,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      selectedColor: navy,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? navy : border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
    );
  }

  InputDecoration _inputDecoration(String hint, {Widget? prefix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9AA8C2), fontSize: 11),
      prefixIcon: prefix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: blue, width: 1.3),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: Color(0xFF5272B6),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
        ),
      );
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: Color(0xFF263B70),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFDCEBF4);
    canvas.drawRect(Offset.zero & size, background);

    final park = Paint()..color = const Color(0xFFC8E5D0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(12, 12, 66, 34),
        const Radius.circular(5),
      ),
      park,
    );

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height * .28),
      Offset(size.width, size.height * .48),
      road,
    );
    canvas.drawLine(
      Offset(size.width * .18, 0),
      Offset(size.width * .34, size.height),
      road,
    );
    canvas.drawLine(
      Offset(size.width * .72, 0),
      Offset(size.width * .65, size.height),
      road,
    );
    canvas.drawLine(
      Offset(0, size.height * .82),
      Offset(size.width, size.height * .70),
      road,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
