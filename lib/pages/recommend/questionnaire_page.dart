import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import '../../data/data_repository.dart';
import '../../models/version.dart';
import '../../theme/app_theme.dart';
import '../home/version_detail_page.dart';

class QuestionnairePage extends StatefulWidget {
  const QuestionnairePage({super.key});

  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  int _step = 0;
  int? _focus;
  int? _health;
  int? _budget;
  int? _overseas;
  InsuranceVersion? _recommended;

  static const _questions = [
    '您更关注什么方面？',
    '您的健康状况？',
    '预算倾向？',
    '是否需要海外就医服务？',
  ];

  static const _options = [
    ['基础保障', '特疗补充', '高端服务', '慢病管理'],
    ['健康体', '有异常或慢病'],
    ['经济型', '标准型', '旗舰型'],
    ['需要', '不需要'],
  ];

  void _select(int value) {
    setState(() {
      switch (_step) {
        case 0: _focus = value;
        case 1: _health = value;
        case 2: _budget = value;
        case 3: _overseas = value;
      }
      if (_step < 3) {
        _step++;
      } else {
        _recommend();
      }
    });
  }

  InsuranceVersion? _findByName(String keyword) {
    final repo = context.read<DataRepository>();
    return repo.versions.firstWhereOrNull((v) => v.name.contains(keyword));
  }

  void _recommend() {
    final repo = context.read<DataRepository>();
    InsuranceVersion? result;

    if (_health == 1) {
      // 健康异常/慢病：优先易核系列
      result = _budget == 2 ? _findByName('尊享易核') : _findByName('易核');
    } else if (_focus == 1) {
      // 关注特疗补充：加享版
      result = _budget == 2 ? _findByName('加享') : _findByName('加享');
    } else if (_overseas == 0 || _budget == 2) {
      // 需要海外就医或旗舰预算：颐享/尊享
      result = _budget == 2 ? _findByName('颐享') : _findByName('尊享');
    } else {
      // 默认：预算高选尊享，否则惠享
      result = _budget == 2 ? _findByName('尊享') : _findByName('惠享');
    }

    // 兜底：若按名称未找到，则按权益数量/特性选择最接近的版本。
    result ??= _fallbackRecommend(repo);

    setState(() => _recommended = result);
  }

  InsuranceVersion? _fallbackRecommend(DataRepository repo) {
    final versions = repo.versions;
    if (versions.isEmpty) return null;

    if (_health == 1) {
      return versions.firstWhereOrNull((v) => v.name.contains('易核')) ??
          versions.firstWhereOrNull((v) => v.name.contains('尊享'));
    }
    if (_overseas == 0 || _budget == 2) {
      return versions.firstWhereOrNull((v) => v.name.contains('颐享')) ??
          versions.firstWhereOrNull((v) => v.name.contains('尊享'));
    }
    if (_budget == 0) {
      return versions.firstWhereOrNull((v) => v.name.contains('惠享')) ??
          versions.reduce((a, b) => a.benefitCount < b.benefitCount ? a : b);
    }
    return versions.firstWhereOrNull((v) => v.name.contains('尊享')) ??
        versions.reduce((a, b) => a.benefitCount > b.benefitCount ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    if (_recommended != null) return _buildResult();

    return Scaffold(
      appBar: AppBar(title: const Text('智能推荐')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_step + 1) / 4,
              backgroundColor: AppTheme.lightGreen,
              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryGreen),
            ),
            const SizedBox(height: 8),
            Text('${_step + 1} / 4', style: const TextStyle(color: AppTheme.greyText, fontSize: 12)),
            const SizedBox(height: 40),
            Text(
              _questions[_step],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkText),
            ),
            const SizedBox(height: 32),
            ...List.generate(_options[_step].length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _select(i),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(_options[_step][i], style: const TextStyle(fontSize: 16)),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    return Scaffold(
      appBar: AppBar(title: const Text('推荐结果')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 64),
              const SizedBox(height: 16),
              const Text('推荐方案', style: TextStyle(fontSize: 16, color: AppTheme.greyText)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _recommended!.name,
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              Text(_recommended!.targetAudience, style: const TextStyle(fontSize: 14, color: AppTheme.greyText)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.lightGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: AppTheme.primaryGreen),
                    const SizedBox(width: 8),
                    Expanded(child: Text('特色: ${_recommended!.featuredService}', style: const TextStyle(fontSize: 13))),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _chip(_recommended!.scenarios),
                  const SizedBox(width: 8),
                  _chip('${_recommended!.benefitCount}项权益'),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VersionDetailPage(version: _recommended!),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('查看详情', style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.lightGreen,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen)),
    );
  }
}
