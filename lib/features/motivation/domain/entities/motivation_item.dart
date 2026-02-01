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

  factory MotivationItem.fromJson(Map<String, dynamic> json) {
    return MotivationItem(
      id: json['id'] as String,
      content: json['content'] as String,
      author: json['author'] as String? ?? '',
      isImage: json['isImage'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'author': author,
      'isImage': isImage,
    };
  }
}
