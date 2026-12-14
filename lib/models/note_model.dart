class Note {
  final int? id;
  final String title;
  final String content;
  final String? imagePath;
  final String createdAt;

  const Note({
    this.id,
    required this.title,
    required this.content,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'content': content,
        'image_path': imagePath,
        'created_at': createdAt,
      };

  factory Note.fromMap(Map<String, dynamic> map) => Note(
        id: map['id'] as int?,
        title: map['title'] as String? ?? '',
        content: map['content'] as String? ?? '',
        imagePath: map['image_path'] as String?,
        createdAt: map['created_at'] as String? ?? '',
      );
}
