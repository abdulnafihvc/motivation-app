class MotivationItem {
  final String id;
  final String content; // Text or Image URL
  final String author;
  final bool isImage;

  MotivationItem({
    required this.id,
    required this.content,
    this.author = '',
    this.isImage = false,
  });
}
