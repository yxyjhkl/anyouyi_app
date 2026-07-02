import '../models/knowledge_entry.dart';
import '../data/data_repository.dart';

class KnowledgeResult {
  final String summary;
  final List<KnowledgeEntry> entries;
  final String category;

  KnowledgeResult({
    required this.summary,
    required this.entries,
    this.category = '',
  });
}

class KnowledgeEngine {
  final DataRepository _repo;

  KnowledgeEngine(this._repo);

  List<KnowledgeEntry> get _entries => _repo.knowledgeEntries;

  static const _synonyms = {
    '等待期': ['观察期', '等待时间', '多久生效', '什么时候生效'],
    '犹豫期': ['冷静期', '反悔期', '退保期'],
    '惠享版': ['594', '惠享'],
    '悦享版': ['2650', '悦享'],
    '尊享版': ['596', '尊享', '安医保尊享', '2653'],
    '加享版': ['595', '加享'],
    '颐享版': ['597', '颐享'],
    '易核版': ['易核26', '2656', '慢病', '健康异常'],
    '尊享易核版': ['2659', '尊享易核'],
    '责任免除': ['不保', '不赔', '免责', '除外责任'],
    '免赔额': ['起付线', '自付额'],
    '赔付比例': ['报销比例', '给付比例'],
    '保证续保': ['续保', '20年', '保证续保20年'],
    '预授权': ['事先授权', '审核', '直付审核'],
    '特药': ['特定药品', '靶向药', '院外药', '特效药'],
    'CAR-T': ['细胞免疫', 'cart', '卡替'],
    '质子重离子': ['质重', '重离子', '质子'],
    '直付': ['直结', '一码直付', '直接结算'],
    '住院垫付': ['垫付', '一码垫付'],
    '健康告知': ['健告', '核保', '智能核保'],
  };

  static String normalize(String text) {
    String result = text;
    for (final entry in _synonyms.entries) {
      for (final syn in entry.value) {
        if (result.contains(syn) && !result.contains(entry.key)) {
          result = result.replaceAll(syn, entry.key);
        }
      }
    }
    return result;
  }

  KnowledgeResult? query(String input) {
    final text = normalize(input.trim());
    if (text.isEmpty) return null;

    final matched = <KnowledgeEntry>[];

    for (final entry in _entries) {
      for (final kw in entry.keywords) {
        if (text.contains(kw)) {
          matched.add(entry);
          break;
        }
      }
    }

    if (matched.isEmpty) return null;

    final catCounts = <String, int>{};
    for (final e in matched) {
      catCounts[e.category] = (catCounts[e.category] ?? 0) + 1;
    }
    if (catCounts.isEmpty) return null;
    final bestCat = catCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    final catEntries = matched.where((e) => e.category == bestCat).toList();

    return KnowledgeResult(
      summary: '为您找到${catEntries.length}条相关解答：',
      entries: catEntries,
      category: bestCat,
    );
  }
}
