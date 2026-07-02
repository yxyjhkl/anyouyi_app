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
      id: json['id'] as String,
      category: json['category'] as String,
      keywords: List<String>.from((json['keywords'] as List?) ?? []),
      question: json['question'] as String,
      answer: json['answer'] as String,
      products: List<String>.from((json['products'] as List?) ?? []),
      scope: (json['scope'] as String?) ?? '',
    );
  }
}
