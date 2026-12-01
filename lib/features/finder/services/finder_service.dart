
import '../models/found_report.dart';

class PublicFoundItem {
  final String tagId;
  final String name;
  final String description;
  final String imageUrl;
  final String category;
  final String ownerDisplayName;

  const PublicFoundItem({
    required this.tagId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.ownerDisplayName,
  });
}

class FinderService {
  // DEMO DATA - replace with backend data later.
  static const Map<String, PublicFoundItem> _demoItems = {
    'TKQ2-9XMA': PublicFoundItem(
      tagId: 'TKQ2-9XMA',
      name: 'Max',
      description: 'Help Max get home safely. '
          'The owner’s details stay private.',
      imageUrl: '',
      category: 'Pet',
      ownerDisplayName: 'Max’s owner',
    ),
    'DEMO-001': PublicFoundItem(
      tagId: 'DEMO-001',
      name: 'Lost Backpack',
      description: 'This backpack belongs to someone '
          'who registered it with Foundly.',
      imageUrl: '',
      category: 'Personal item',
      ownerDisplayName: 'Item owner',
    ),
  };

  Future<PublicFoundItem?> getPublicItem(String tagId) async {
    // Simulate loading.
    await Future.delayed(const Duration(milliseconds: 400));

    return _demoItems[tagId];
  }

  Future<bool> submitFoundReport(FoundReport report) async {
    // DEMO: no database storage yet.
    await Future.delayed(const Duration(milliseconds: 500));

    print('Found report submitted:');
    print('Tag ID: ${report.tagId}');
    print('Location: ${report.location}');
    print('Message: ${report.message}');

    return true;
  }
}
