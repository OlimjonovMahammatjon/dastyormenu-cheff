class MenuItem {
  final String id;
  final String name;
  final String category;
  final int prepTime; // in minutes
  final String imageAsset;

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.prepTime,
    required this.imageAsset,
  });
}
