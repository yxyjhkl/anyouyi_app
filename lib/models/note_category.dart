class NoteItem {
  final String title;
  final String content;

  NoteItem({required this.title, required this.content});

  factory NoteItem.fromJson(Map<String, dynamic> json) {
    return NoteItem(
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
    );
  }
}

class NoteCategory {
  final String category;
  final List<NoteItem> items;

  NoteCategory({required this.category, required this.items});

  factory NoteCategory.fromJson(Map<String, dynamic> json) {
    return NoteCategory(
      category: (json['category'] as String?) ?? '',
      items: (json['items'] as List?)
          ?.map((e) => NoteItem.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
    );
  }
}
