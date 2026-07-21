class KnowledgeEntry {
  final String id;
  final String category;
  final List<String> keywords;
  final String question;
  final String answer;
  final List<String> products;
  final String scope;

  KnowledgeEntry({
    required this.id,
    required this.category,
    required this.keywords,
    required this.question,
    required this.answer,
    required this.products,
    required this.scope,
  });

  factory KnowledgeEntry.fromJson(Map<String, dynamic> json) {
    return KnowledgeEntry(
      id: (json['id'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      keywords: _toStringList(json['keywords']),
      question: (json['question'] as String?) ?? '',
      answer: (json['answer'] as String?) ?? '',
      products: _toStringList(json['products']),
      scope: (json['scope'] as String?) ?? '',
    );
  }

  static List<String> _toStringList(dynamic value) {
    if (value is! List) return [];
    return value.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
  }
}
