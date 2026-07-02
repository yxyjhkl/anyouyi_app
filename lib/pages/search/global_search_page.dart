import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/data_repository.dart';
import '../../theme/app_theme.dart';

class GlobalSearchPage extends StatefulWidget {
  const GlobalSearchPage({super.key});

  @override
  State<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _SearchResult {
  final String type;
  final String title;
  final String content;
  final String source;
  _SearchResult({required this.type, required this.title, required this.content, required this.source});
}

const _searchHistoryKey = 'search_history';
const _maxHistory = 10;

const _hotQueries = [
  '等待期', '犹豫期', '免赔额', '保证续保', '特药',
  'CAR-T', '质子重离子', '直付', '住院垫付', '豁免',
  '加享版', '尊享版', '健康告知', '责任免除', '赔付比例',
];

class _GlobalSearchPageState extends State<GlobalSearchPage> {
  final _controller = TextEditingController();
  final _results = <_SearchResult>[];
  bool _searched = false;
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _history = prefs.getStringList(_searchHistoryKey) ?? []);
  }

  Future<void> _saveQuery(String q) async {
    if (q.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = List<String>.from(_history);
    list.remove(q);
    list.insert(0, q);
    if (list.length > _maxHistory) list.removeLast();
    await prefs.setStringList(_searchHistoryKey, list);
    setState(() => _history = list);
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_searchHistoryKey);
    setState(() => _history = []);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    _saveQuery(q);

    final repo = context.read<DataRepository>();
    final text = q;
    final results = <_SearchResult>[];

    for (final entry in repo.knowledgeEntries) {
      final kw = entry.keywords.join(' ');
      if (kw.contains(text) || entry.question.contains(text) || entry.answer.contains(text)) {
        results.add(_SearchResult(
          type: entry.category,
          title: entry.question,
          content: entry.answer.substring(0, entry.answer.length.clamp(0, 120)),
          source: '知识库',
        ));
      }
    }

    final salesRaw = repo.salesAssistantRaw;
    if (salesRaw != null) {
      final scripts = (salesRaw['scripts'] as List?) ?? [];
      for (final s in scripts) {
        final m = s as Map;
        if ((m['scenario'] as String?)?.contains(text) == true || (m['content'] as String?)?.contains(text) == true) {
          results.add(_SearchResult(
            type: '话术', title: m['scenario'] as String,
            content: (m['content'] as String).substring(0, (m['content'] as String).length.clamp(0, 120)),
            source: '销售话术',
          ));
        }
      }
      final objections = (salesRaw['objections'] as List?) ?? [];
      for (final o in objections) {
        final m = o as Map;
        if ((m['question'] as String?)?.contains(text) == true || (m['keyPoint'] as String?)?.contains(text) == true) {
          results.add(_SearchResult(
            type: '异议', title: m['question'] as String,
            content: m['keyPoint'] as String, source: '异议处理',
          ));
        }
      }
    }

    final manualRaw = repo.serviceManualRaw;
    if (manualRaw != null) {
      final versions = (manualRaw['versions'] as Map?) ?? {};
      for (final vEntry in versions.entries) {
        final verName = vEntry.key;
        final scenes = (vEntry.value['serviceScene'] as List?) ?? [];
        for (final scene in scenes) {
          final services = (scene['services'] as List?) ?? [];
          for (final svc in services) {
            final m = svc as Map;
            if ((m['name'] as String?)?.contains(text) == true || (m['content'] as String?)?.contains(text) == true) {
              results.add(_SearchResult(
                type: '服务', title: '$verName · ${m['name']}',
                content: (m['content'] as String).substring(0, (m['content'] as String).length.clamp(0, 120)),
                source: '服务手册',
              ));
            }
          }
        }
      }
    }

    for (final dir in repo.versionDirectories) {
      if (dir.name.contains(text) || dir.notes.contains(text) || dir.hospitalType.contains(text)) {
        results.add(_SearchResult(
          type: '版本', title: dir.name,
          content: dir.notes.isNotEmpty ? dir.notes : dir.hospitalType,
          source: '版本目录',
        ));
      }
    }

    setState(() {
      _results.clear();
      _results.addAll(results);
      _searched = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
            hintText: '搜索知识库、话术、服务…',
            hintStyle: TextStyle(color: Colors.white60),
            border: InputBorder.none,
          ),
          onSubmitted: (_) => _search(),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: _search),
        ],
      ),
      body: _searched
          ? _results.isEmpty
              ? _buildEmptyResult()
              : _buildResults()
          : _buildIdle(),
    );
  }

  Widget _buildIdle() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_history.isNotEmpty) ...[
            Row(
              children: [
                const Text('最近搜索', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.darkText)),
                const Spacer(),
                GestureDetector(
                  onTap: _clearHistory,
                  child: const Icon(Icons.delete_outline, size: 18, color: AppTheme.greyText),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _history.map((h) => _historyChip(h)).toList(),
            ),
            const SizedBox(height: 20),
          ],
          const Text('热门搜索', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _hotQueries.map((h) => _hotChip(h)).toList(),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                const Icon(Icons.tips_and_updates, size: 28, color: AppTheme.primaryGreen),
                const SizedBox(height: 8),
                const Text('试试搜索', style: TextStyle(fontSize: 13, color: AppTheme.darkText)),
                Text('「等待期」「免赔额」「加享版」「保证续保」等关键词', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyChip(String label) {
    return ActionChip(
      avatar: const Icon(Icons.history, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: () {
        _controller.text = label;
        _search();
      },
    );
  }

  Widget _hotChip(String label) {
    return ActionChip(
      avatar: const Icon(Icons.trending_up, size: 14, color: AppTheme.primaryGreen),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      side: BorderSide.none,
      backgroundColor: AppTheme.lightGreen,
      onPressed: () {
        _controller.text = label;
        _search();
      },
    );
  }

  Widget _buildEmptyResult() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 12),
          const Text('未找到相关内容', style: TextStyle(fontSize: 15, color: AppTheme.greyText)),
          const SizedBox(height: 4),
          const Text('试试其他关键词或查看热门搜索', style: TextStyle(fontSize: 12, color: AppTheme.greyText)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _hotQueries.take(8).map((h) => _hotChip(h)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _results.length,
      itemBuilder: (_, i) => _buildResultCard(_results[i]),
    );
  }

  Widget _buildResultCard(_SearchResult r) {
    final iconMap = {'知识库': Icons.lightbulb, '销售话术': Icons.chat, '异议处理': Icons.help, '服务手册': Icons.description, '版本目录': Icons.list_alt};
    final colorMap = {'知识库': Colors.blue, '销售话术': Colors.orange, '异议处理': Colors.red, '服务手册': AppTheme.primaryGreen, '版本目录': Colors.purple};

    return GestureDetector(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: '${r.title}\n${r.content}${r.source.isNotEmpty ? '\n来源：${r.source}' : ''}'));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('已复制「${r.title}」'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ));
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: (colorMap[r.source] ?? AppTheme.greyText).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(iconMap[r.source] ?? Icons.search, size: 18, color: colorMap[r.source] ?? AppTheme.greyText),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4)),
                        child: Text(r.source, style: TextStyle(fontSize: 10, color: colorMap[r.source] ?? AppTheme.greyText)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(r.content, style: const TextStyle(fontSize: 12, color: AppTheme.greyText), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
