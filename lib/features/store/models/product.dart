
class Product {
  final String id;
  final String name;
  final String description;
  final String category;
  final int priceDzd;
  final int priceXp;
  final String icon;
  final bool isPopular;
  final bool isNew;
  final int? packSize;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.priceDzd,
    required this.priceXp,
    required this.icon,
    this.isPopular = false,
    this.isNew = false,
    this.packSize,
  });

  bool get isFamilyPack => packSize != null;
}
