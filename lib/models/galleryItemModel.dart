class GalleryItem {
  final String? id;
  final String imagePath;
  final String title;
  final String author;
  final String description;
  final List<String> tags;

  GalleryItem({
    this.id,
    required this.imagePath,
    required this.title,
    required this.author,
    required this.description,
    required this.tags,
  });

  Map<String, dynamic> toMap() {
    return {
      'imagePath': imagePath,
      'title': title,
      'author': author,
      'description': description,
      'tags': tags,
    };
  }

  factory GalleryItem.fromMap(Map<String, dynamic> map, String id) {
    return GalleryItem(
      id: id,
      imagePath: map['imagePath'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      description: map['description'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
    );
  }

  GalleryItem copyWith({
    String? id,
    String? imagePath,
    String? title,
    String? author,
    String? description,
    List<String>? tags,
  }) {
    return GalleryItem(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      title: title ?? this.title,
      author: author ?? this.author,
      description: description ?? this.description,
      tags: tags ?? this.tags,
    );
  }
}