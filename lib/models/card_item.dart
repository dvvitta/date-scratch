class CardItem {
  final String id;
  final String title;
  final String category;
  bool isScratched;

  CardItem({
    required this.id,
    required this.title,
    required this.category,
    this.isScratched = false,
  });
}