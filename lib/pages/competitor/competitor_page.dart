import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../theme/app_theme.dart';

class CompetitorPage extends StatefulWidget {
  const CompetitorPage({super.key});

  @override
  State<CompetitorPage> createState() => _CompetitorPageState();
}

class _CompetitorPageState extends State<CompetitorPage> {
  /// 当前作为对比基准的平安产品 id，默认 e生保长期医疗。
  String _baseProductId = 'pingan_eshengbao';

  static const _dimensionKeys = [
    'waitingPeriod', 'deductible', 'reimbursementRate', 'annualLimit',
    'renewalType', 'renewalPeriod', 'hospitalScope', 'protonHeavyIon',
    'cancerDrug', 'paymentService', 'greenChannel', 'notes',
  ];

  static const _dimensionLabels = [
    '等待期', '免赔额', '报销比例', '年度限额',
    '续保条件', '保证续保期间', '医院范围', '质子重离子',
    '恶性肿瘤特药', '垫付服务', '绿通服务', '备注',
  ];

  static const double _dimColWidth = 85;
  static const double _compColWidth = 155;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();
    final raw = repo.competitorRaw;
    final competitors = (raw?['competitors'] as List<dynamic>?) ?? [];
    final pinganProducts = competitors
        .whereType<Map<String, dynamic>>()
        .where((c) => c['company'] == '平安健康')
        .toList();
    // 若当前基准产品不在平安产品列表中（如数据变化），回退到第一个。
    if (!pinganProducts.any((c) => c['id'] == _baseProductId) && pinganProducts.isNotEmpty) {
      _baseProductId = pinganProducts.first['id'] as String;
    }
    final comparisons = _computeComparisons(competitors, _baseProductId);

    return Scaffold(
      appBar: AppBar(title: const Text('同业百万医疗对比')),
      body: competitors.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildIntroCard(),
                const SizedBox(height: 8),
                _buildComparisonTable(competitors),
                const SizedBox(height: 16),
                _buildAdvantageSection(comparisons, pinganProducts),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  List<_DimensionComparison> _computeComparisons(List<dynamic> competitors, String baseId) {
    final base = competitors.cast<Map<String, dynamic>>().firstWhere(
      (c) => c['id'] == baseId,
    );
    final results = <_DimensionComparison>[];
    for (int i = 0; i < _dimensionKeys.length; i++) {
      final key = _dimensionKeys[i];
      final baseVal = base['details'][key] ?? '';
      final better = <String>[];
      final worse = <String>[];
      for (final comp in competitors) {
        final c = comp as Map<String, dynamic>;
        if (c['id'] == baseId) continue;
        final val = c['details'][key] ?? '';
        final cmp = _compareValues(key, val, baseVal);
        if (cmp > 0) better.add(c['company']);
        if (cmp < 0) worse.add(c['company']);
      }
      results.add(_DimensionComparison(
        label: _dimensionLabels[i],
        baseValue: baseVal,
        better: better,
        worse: worse,
      ));
    }
    return results;
  }

  int _compareValues(String key, String a, String b) {
    if (a == b) return 0;
    switch (key) {
      case 'waitingPeriod':
        final da = _extractDays(a);
        final db = _extractDays(b);
        if (da < db) return 1;
        if (da > db) return -1;
        return 0;
      case 'deductible':
        final aZero = a.contains('0免赔');
        final bZero = b.contains('0免赔');
        if (aZero && !bZero) return 1;
        if (!aZero && bZero) return -1;
        final aReduce = a.contains('递减') || a.contains('下调') || a.contains('共享');
        final bReduce = b.contains('递减') || b.contains('下调') || b.contains('共享');
        if (aReduce && !bReduce) return 1;
        if (!aReduce && bReduce) return -1;
        return 0;
      case 'reimbursementRate':
        final a100 = a.contains('100%');
        final b100 = b.contains('100%');
        if (a100 && !b100) return 1;
        if (!a100 && b100) return -1;
        final aUniv = a.contains('不限社保');
        final bUniv = b.contains('不限社保');
        if (aUniv && !bUniv) return 1;
        if (!aUniv && bUniv) return -1;
        return 0;
      case 'renewalType':
        final aG = a.contains('保证续保');
        final bG = b.contains('保证续保');
        if (aG && !bG) return 1;
        if (!aG && bG) return -1;
        return 0;
      case 'renewalPeriod':
        if (a.contains('终身') && !b.contains('终身')) return 1;
        if (!a.contains('终身') && b.contains('终身')) return -1;
        final ya = _extractYears(a);
        final yb = _extractYears(b);
        if (ya > yb) return 1;
        if (ya < yb) return -1;
        return 0;
      case 'protonHeavyIon':
      case 'cancerDrug':
      case 'paymentService':
      case 'greenChannel':
        final aHas = a.startsWith('有');
        final bHas = b.startsWith('有');
        final aOpt = a.startsWith('可选');
        final bOpt = b.startsWith('可选');
        final aNone = a.startsWith('无');
        final bNone = b.startsWith('无');
        if (aHas && !bHas) return 1;
        if (!aHas && bHas) return -1;
        if (aOpt && bNone) return 1;
        if (aNone && bOpt) return -1;
        return 0;
      default:
        return 0;
    }
  }

  int _extractDays(String text) {
    final m = RegExp(r'(\d+)天').firstMatch(text);
    return m != null ? int.parse(m.group(1)!) : 999;
  }

  int _extractYears(String text) {
    final m = RegExp(r'(\d+)年').firstMatch(text);
    return m != null ? int.parse(m.group(1)!) : 0;
  }

  Color _cellColor(int dimIndex, Map<String, dynamic> comp, List<dynamic> competitors, String baseId) {
    final base = competitors.cast<Map<String, dynamic>>().firstWhere(
      (c) => c['id'] == baseId,
    );
    final key = _dimensionKeys[dimIndex];
    final val = comp['details'][key] ?? '';
    final baseVal = base['details'][key] ?? '';
    final cmp = _compareValues(key, val, baseVal);
    if (cmp > 0) return const Color(0xFFE8F5E9);
    if (cmp < 0) return const Color(0xFFFFEBEE);
    return Colors.transparent;
  }

  Widget _buildIntroCard() {
    return const Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.compare_arrows, color: AppTheme.primaryGreen, size: 20),
                SizedBox(width: 8),
                Text('对比说明',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
              ],
            ),
            SizedBox(height: 8),
            Text(
              '本页面汇总了市面上主流百万医疗产品的核心保障维度与增值服务对比，'
              '帮助保险顾问和客户全面了解各产品之间的差异，做出更明智的选择。'
              '滑动表格可查看全部产品的详细对比信息；下方可选择具体的平安产品作为对比基准。',
              style: TextStyle(fontSize: 12, color: AppTheme.greyText, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonTable(List<dynamic> competitors) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: AppTheme.lightGreen,
            child: const Text('产品维度对比表',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryGreen)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTableHeader(competitors),
                ...List.generate(_dimensionKeys.length, (i) => _buildDataRow(i, competitors)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(List<dynamic> competitors) {
    return Container(
      color: AppTheme.primaryGreen,
      child: Row(
        children: [
          _tableHeaderCell('维度', _dimColWidth, Colors.white),
          for (final comp in competitors)
            _tableHeaderCell(
              '${(comp as Map<String, dynamic>)['company']}\n${comp['product']}',
              _compColWidth,
              Colors.white70,
            ),
        ],
      ),
    );
  }

  Widget _tableHeaderCell(String text, double width, Color textColor) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Colors.white24)),
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildDataRow(int dimIndex, List<dynamic> competitors) {
    final key = _dimensionKeys[dimIndex];
    final label = _dimensionLabels[dimIndex];
    final rowBg = dimIndex.isEven ? Colors.grey.shade50 : Colors.white;

    return Container(
      color: rowBg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _dimensionLabelCell(label),
          for (final comp in competitors)
            _dataCell(
              (comp as Map<String, dynamic>)['details'][key] ?? '',
              _cellColor(dimIndex, comp, competitors, _baseProductId),
            ),
        ],
      ),
    );
  }

  Widget _dimensionLabelCell(String label) {
    return SizedBox(
      width: _dimColWidth,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.darkText),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _dataCell(String text, Color bgColor) {
    return SizedBox(
      width: _compColWidth,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(right: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 11, color: AppTheme.darkText),
          softWrap: true,
        ),
      ),
    );
  }

  Widget _buildAdvantageSection(List<_DimensionComparison> comparisons, List<Map<String, dynamic>> pinganProducts) {
    final baseProduct = pinganProducts.firstWhere(
      (c) => c['id'] == _baseProductId,
      orElse: () => pinganProducts.isNotEmpty ? pinganProducts.first : <String, dynamic>{'product': '平安E生保'},
    );
    final baseLabel = baseProduct['product'] ?? '平安E生保';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: AppTheme.lightGreen,
            child: const Row(
              children: [
                Icon(Icons.star, color: AppTheme.primaryGreen, size: 18),
                SizedBox(width: 6),
                Text('与平安产品对比',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryGreen)),
              ],
            ),
          ),
          // 平安基准产品选择器
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: DropdownButtonFormField<String>(
              key: ValueKey(_baseProductId),
              initialValue: _baseProductId,
              decoration: const InputDecoration(
                labelText: '选择对比基准（平安产品）',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                prefixIcon: Icon(Icons.compare_arrows, size: 20),
              ),
              items: pinganProducts.map((c) => DropdownMenuItem<String>(
                value: c['id'] as String,
                child: Text('${c['product']}', style: const TextStyle(fontSize: 13)),
              )).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _baseProductId = val);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Text(
              '以下对比以「$baseLabel」为基准，逐项分析各产品在各维度上的相对优劣势。'
              '绿色条目表示该维度优于基准产品，红色表示劣于基准产品。',
              style: const TextStyle(fontSize: 11, color: AppTheme.greyText, height: 1.4),
            ),
          ),
          ...comparisons.map((dc) => _buildComparisonCard(dc, baseLabel)),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildComparisonCard(_DimensionComparison dc, String baseLabel) {
    final hasBetter = dc.better.isNotEmpty;
    final hasWorse = dc.worse.isNotEmpty;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(dc.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.darkText)),
                const Spacer(),
                Text('$baseLabel: ', style: const TextStyle(fontSize: 10, color: AppTheme.greyText)),
                Flexible(
                  child: Text(dc.baseValue, style: const TextStyle(fontSize: 10, color: AppTheme.primaryGreen)),
                ),
              ],
            ),
            if (hasBetter) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('优势', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dc.better.join('、'),
                      style: const TextStyle(fontSize: 11, color: Colors.green),
                    ),
                  ),
                ],
              ),
            ],
            if (hasWorse) ...[
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('劣势', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red)),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dc.worse.join('、'),
                      style: const TextStyle(fontSize: 11, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DimensionComparison {
  final String label;
  final String baseValue;
  final List<String> better;
  final List<String> worse;

  const _DimensionComparison({
    required this.label,
    required this.baseValue,
    required this.better,
    required this.worse,
  });
}
