import 'package:material_ui/material_ui.dart';

class InventoryCategory {
  const InventoryCategory({
    required this.name,
    required this.imageAsset,
    required this.icon,
    required this.color,
  });

  final String name;
  final String imageAsset;
  final IconData icon;
  final Color color;
}

class CategoryCatalog {
  CategoryCatalog._();

  static const List<InventoryCategory> items = [
    InventoryCategory(
      name: 'Food',
      imageAsset: 'assets/images/categories/food.jpg',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFEA580C),
    ),
    InventoryCategory(
      name: 'Water',
      imageAsset: 'assets/images/categories/water.jpg',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF0284C7),
    ),
    InventoryCategory(
      name: 'Medicine',
      imageAsset: 'assets/images/categories/medicine.jpg',
      icon: Icons.medication_rounded,
      color: Color(0xFF7C3AED),
    ),
    InventoryCategory(
      name: 'First Aid',
      imageAsset: 'assets/images/categories/first_aid.jpg',
      icon: Icons.medical_services_rounded,
      color: Color(0xFFDC2626),
    ),
    InventoryCategory(
      name: 'Clothing',
      imageAsset: 'assets/images/categories/clothing.jpg',
      icon: Icons.checkroom_rounded,
      color: Color(0xFF0D9488),
    ),
    InventoryCategory(
      name: 'Equipment',
      imageAsset: 'assets/images/categories/equipment.jpg',
      icon: Icons.handyman_rounded,
      color: Color(0xFF2563EB),
    ),
    InventoryCategory(
      name: 'Others',
      imageAsset: 'assets/images/categories/others.jpg',
      icon: Icons.inventory_2_rounded,
      color: Color(0xFFD97706),
    ),
  ];

  static InventoryCategory byName(String name) {
    final normalized = normalize(name);
    return items.firstWhere(
      (c) => c.name == normalized,
      orElse: () => items.last,
    );
  }

  static String normalize(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'food':
        return 'Food';
      case 'water':
        return 'Water';
      case 'medicine':
      case 'medication':
        return 'Medicine';
      case 'first aid':
      case 'firstaid':
        return 'First Aid';
      case 'clothing':
      case 'apparel':
        return 'Clothing';
      case 'equipment':
      case 'electronics':
      case 'accessories':
      case 'hardware':
        return 'Equipment';
      default:
        return 'Others';
    }
  }

  static String imageFor(String category) => byName(category).imageAsset;

  static IconData iconFor(String category) => byName(category).icon;

  static Color colorFor(String category) => byName(category).color;
}
