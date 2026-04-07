class Note {
  final int? id;
  final String title;
  final String content;
  final bool isFavorite;
  final DateTime createdAt;
  final String? category;

  Note({
    this.id,
    required this.title,
    this.content = '',
    this.isFavorite = false,
    DateTime? createdAt,
    this.category,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'title': title,
    'content': content,
    'is_favorite': isFavorite ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'category': category,
  };

  factory Note.fromMap(Map<String, dynamic> map) => Note(
    id: map['id'],
    title: map['title'],
    content: map['content'] ?? '',
    isFavorite: map['is_favorite'] == 1,
    createdAt: DateTime.parse(map['created_at']),
    category: map['category'],
  );
}