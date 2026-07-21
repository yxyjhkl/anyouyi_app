import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../engine/query_engine.dart';
import '../../engine/knowledge_engine.dart';
import '../../theme/app_theme.dart';
import '../home/version_detail_page.dart';

class QueryPage extends StatefulWidget {
  const QueryPage({super.key});

  @override
  State<QueryPage> createState() => _QueryPageState();
}

class _QueryPageState extends State<QueryPage> {
  final _controller = TextEditingController();
  QueryResult? _result;
  KnowledgeResult? _knowledgeResult;
  QueryEngine? _engine;
  KnowledgeEngine? _knowledgeEngine;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repo = context.read<DataRepository>();
    _engine ??= QueryEngine(repo);
    _knowledgeEngine ??= KnowledgeEngine(repo);
  }

  bool _isDrugQuery(String text) {
    return text.contains('特药') ||
        text.contains('药品') ||
        text.contains('药械') ||
        text.contains('药目录') ||
        text.contains('药清单') ||
        text.contains('靶向药') ||
        text.contains('院外药');
  }

  void _search() {
    if (_engine == null) return;
    
    final text = _controller.text;
    
    if (_isDrugQuery(text)) {
      final knowResult = _knowledgeEngine!.query(text);
      if (knowResult != null) {
        setState(() {
          _knowledgeResult = knowResult;
          _result = null;
        });
        return;
      }
    }

    final engResult = _engine!.query(text);
    if (engResult != null && !engResult.summary.startsWith('抱歉')) {
      setState(() {
        _result = engResult;
        _knowledgeResult = null;
      });
      return;
    }

    final knowResult = _knowledgeEngine!.query(text);
    if (knowResult != null) {
      setState(() {
        _knowledgeResult = knowResult;
        _result = null;
      });
      return;
    }

    setState(() {
      _result = engResult;
      _knowledgeResult = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _engine = null;
    _knowledgeEngine = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return       Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(context).openDrawer()),
        title: const Text('智能问答')),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppTheme.greyText),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: '输入问题，如"免赔额是多少"',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: AppTheme.greyText, fontSize: 14),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: AppTheme.primaryGreen),
                  onPressed: _search,
                ),
              ],
            ),
          ),
          if (_result != null || _knowledgeResult != null)
            Expanded(
              child: ListView(
                children: [
                  if (_result != null) _buildQueryResult(),
                  if (_knowledgeResult != null) _buildKnowledgeResult(),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '💡 试试问：等待期多少天？CAR-T能报吗？惠享版和悦享版区别？保费怎么算？续保条件是什么？',
                      style: TextStyle(color: AppTheme.greyText, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          if (_result == null && _knowledgeResult == null)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 20),
                  Center(child: Icon(Icons.chat_bubble_outline, size: 48, color: AppTheme.greyText.withValues(alpha: 0.3))),
                  const SizedBox(height: 12),
                  const Center(child: Text('输入问题，查询产品权益或知识问答', style: TextStyle(color: AppTheme.greyText, fontSize: 15))),
                  const SizedBox(height: 24),
                  const Padding(padding: EdgeInsets.only(left: 8, bottom: 8), child: Text('热门查询', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkText))),
                  ..._suggestionChips([
                    '免赔额是多少？', '等待期多少天？', '犹豫期多久？', '能续保到几岁？',
                    '哪些医院可以报销？', '特药目录有哪些？', 'CAR-T能报吗？',
                    '有陪诊服务吗？', '住院垫付怎么用？', '质子重离子怎么报销？',
                    '惠享版和悦享版区别', '尊享版有什么优势？', '加享版值得买吗？',
                    'DRG政策是什么？', '保费怎么计算？', '投保年龄限制？',
                  ]),
                  const SizedBox(height: 24),
                  const Padding(padding: EdgeInsets.only(left: 8, bottom: 8), child: Text('按分类查询', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkText))),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['保障责任', '投保规则', '增值服务', '药械目录', '续保条款', '免赔额'].map((cat) => InputChip(
                      label: Text(cat, style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen)),
                      backgroundColor: AppTheme.lightGreen,
                      onPressed: () { _controller.text = cat; _search(); },
                    )).toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _suggestionChips(List<String> items) {
    final span = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      span.add(
        GestureDetector(
          onTap: () {
            _controller.text = items[i];
            _search();
          },
          child: Container(
            margin: const EdgeInsets.only(right: 6, bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(16)),
            child: Text(items[i], style: const TextStyle(fontSize: 12, color: AppTheme.darkText)),
          ),
        ),
      );
    }
    return [Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Wrap(children: span),
    )];
  }

  Widget _buildQueryResult() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.smart_toy, color: AppTheme.primaryGreen, size: 20),
              SizedBox(width: 8),
              Text('权益查询', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 10),
          Text(_result!.summary, style: const TextStyle(fontSize: 14, height: 1.5, color: AppTheme.darkText)),
          if (_result!.versions != null && _result!.versions!.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _result!.versions!.map((v) {
                return ActionChip(
                  label: Text(v.name, style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => VersionDetailPage(version: v)),
                    );
                  },
                  backgroundColor: AppTheme.lightGreen,
                  avatar: const Icon(Icons.visibility, size: 16, color: AppTheme.primaryGreen),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKnowledgeResult() {
    return Column(
      children: [
        if (_knowledgeResult!.entries.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _knowledgeResult!.category,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGreen,
              ),
            ),
          ),
        ..._knowledgeResult!.entries.map((entry) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.question,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.darkText),
                ),
                const SizedBox(height: 8),
                Text(
                  entry.answer,
                  style: const TextStyle(fontSize: 13, height: 1.5, color: AppTheme.darkText),
                ),
                if (entry.products.isNotEmpty && entry.products.first != '通用') ...[
                  const SizedBox(height: 8),
                  const Divider(height: 1),
                  const SizedBox(height: 6),
                  Text(
                    '适用：${entry.products.join('、')}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.greyText),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}
