import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/data_repository.dart';
import '../../models/version.dart';
import '../../models/benefit.dart';
import '../../models/version_directory.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ComparePage extends StatefulWidget {
  final Map<int, String?> selections;

  const ComparePage({super.key, required this.selections});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  final _screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();
    final entries = widget.selections.entries.toList();
    if (entries.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('版本对比')),
        body: const Center(child: Text('请选择至少 2 个版本')),
      );
    }

    final cols = entries.map((e) => _ColumnInfo(
      label: _buildLabel(repo, e.key, e.value),
      version: repo.getVersionById(e.key)!,
      dir: repo.getDirectoryByVersionId(e.key),
      addonVersion: e.value != null ? repo.versions.firstWhere((v) => v.name.contains('加享'), orElse: () => repo.versions.first) : null,
      addonPlan: e.value,
    )).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${cols.length}个版本对比'),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CompareSelectPage())),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _share,
          ),
        ],
      ),
      body: Screenshot(
        controller: _screenshotController,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _headerRow(cols.map((c) => c.label).toList()),
              if (cols.length > 3)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  color: AppTheme.lightGreen,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.swipe, size: 14, color: Colors.grey[500]),
                      const SizedBox(width: 6),
                      Text('← 左右滑动查看全部 ${cols.length} 列 →', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    ],
                  ),
                ),
              _DirectorySection(cols: cols),
              _benefitSectionCombined(cols, repo.benefits),
            ],
          ),
        ),
      ),
    );
  }

  String _buildLabel(DataRepository repo, int versionId, String? plan) {
    final v = repo.getVersionById(versionId);
    if (v == null) return '未知';
    if (plan != null) return '${v.name}+加享$plan';
    return v.name;
  }

  Future<void> _share() async {
    try {
      final uint8List = await _screenshotController.capture(pixelRatio: 2.0);
      if (uint8List == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/版本对比.png');
      await file.writeAsBytes(uint8List);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: '${widget.selections.length}个版本对比 - 安有医权益',
        ),
      );
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('分享失败')));
    }
  }

  static Widget _headerRow(List<String> names) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: AppTheme.lightGreen,
      child: Row(
        children: [
          const SizedBox(width: 100),
          ...names.map((n) => Expanded(child: Center(child: Text(n, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))))),
        ],
      ),
    );
  }
}

class _ColumnInfo {
  final String label;
  final InsuranceVersion version;
  final VersionDirectory? dir;
  final InsuranceVersion? addonVersion;
  final String? addonPlan;

  _ColumnInfo({
    required this.label,
    required this.version,
    this.dir,
    this.addonVersion,
    this.addonPlan,
  });
}

class _DirectorySection extends StatelessWidget {
  final List<_ColumnInfo> cols;
  const _DirectorySection({required this.cols});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '核心参数'),
        _infoRow('等待期', cols.map((c) {
          if (c.addonVersion != null) return '${c.dir?.waitingPeriod ?? '30天'}（加享：30天）';
          return c.dir?.waitingPeriod.isNotEmpty == true ? c.dir!.waitingPeriod : '30天';
        }).toList()),
        _infoRow('犹豫期', cols.map((c) => c.dir?.trialPeriod.isNotEmpty == true ? c.dir!.trialPeriod : '15天').toList()),
        _infoRow('首次投保年龄', cols.map((c) => c.dir?.firstInsuredAge.isNotEmpty == true ? c.dir!.firstInsuredAge : '0-60岁').toList()),
        _infoRow('保障区域', cols.map((c) {
          final base = c.dir?.coverageRegion.isNotEmpty == true ? c.dir!.coverageRegion : '中国内地';
          if (c.addonPlan == 'plan3' || c.addonPlan == 'plan4' || c.addonPlan == 'plan5') return '$base + 全球';
          return base;
        }).toList()),
        const SectionHeader(title: '药品和医院目录'),
        _infoRow('一般药械目录', cols.map((c) => c.dir?.generalDrugList ?? 'NMPA批准目录').toList()),
        _boolRow('互联网医院药品', cols.map((c) => c.dir?.internetHospitalDrugs ?? false).toList()),
        _boolRow('恶性肿瘤特药', cols.map((c) {
          if (c.addonVersion != null) return true;
          return c.dir?.cancerDrugList ?? false;
        }).toList()),
        _boolRow('CAR-T药品', cols.map((c) {
          if (c.addonVersion != null) return true;
          return c.dir?.cartDrugList ?? false;
        }).toList()),
        _boolRow('临床急需进口药', cols.map((c) => c.dir?.clinicalImportDrugs ?? false).toList()),
        _boolRow('基因检测', cols.map((c) {
          if (c.addonVersion != null) return true;
          return c.dir?.geneTestCoverage ?? false;
        }).toList()),
        _infoRow('医院范围', cols.map((c) => c.dir?.hospitalType ?? '二级及以上定点医院').toList()),
        _boolRow('昂贵医院除外', cols.map((c) => c.dir?.excludeExpensive ?? true).toList()),
        _boolRow('直付服务', cols.map((c) => c.dir?.directBilling ?? false).toList()),
        _infoRow('保证续保', cols.map((c) {
          if (c.addonVersion != null) return '${c.dir?.guaranteedRenewal ?? '—'}（加享：不保证续保）';
          return c.dir?.guaranteedRenewal ?? '—';
        }).toList()),
        _infoRow('备注', cols.map((c) {
          if (c.addonVersion != null) return '加享${c.addonPlan ?? ''}补充特药/CAR-T/院外药';
          return c.dir?.notes.isNotEmpty == true ? c.dir!.notes : '—';
        }).toList()),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _infoRow(String label, List<String> values) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.08)))),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500))),
          ...values.map((v) => Expanded(child: Center(child: Text(v, style: const TextStyle(fontSize: 11), textAlign: TextAlign.center)))),
        ],
      ),
    );
  }

  Widget _boolRow(String label, List<bool> values) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.08)))),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500))),
          ...values.map((v) => Expanded(
            child: Center(
              child: Icon(v ? Icons.check_circle : Icons.remove_circle, size: 16, color: v ? AppTheme.primaryGreen : AppTheme.greyText),
            ),
          )),
        ],
      ),
    );
  }
}

Widget _benefitSectionCombined(List<_ColumnInfo> cols, List<Benefit> allBenefits) {
  final grouped = <String, List<Benefit>>{};
  for (final b in allBenefits) {
    grouped.putIfAbsent(b.scenario, () => []);
    grouped[b.scenario]!.add(b);
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
              for (final entry in grouped.entries) ...[
        SectionHeader(title: entry.key),
        for (final benefit in entry.value) _benefitRowCombined(benefit, cols),
        const SizedBox(height: 8),
      ],
    ],
  );
}

Widget _benefitRowCombined(Benefit benefit, List<_ColumnInfo> cols) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.08)))),
    child: Row(
      children: [
        SizedBox(width: 90, child: Text(benefit.serviceName, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500))),
        ...cols.map((c) {
          final vb = benefit.versionBenefits.firstWhere(
            (b) => b.versionId == c.version.id,
            orElse: () => VersionBenefitEntry(versionId: c.version.id, frequency: '—'),
          );
          var freq = vb.frequency;
          if (c.addonVersion != null) {
            final vb2 = benefit.versionBenefits.firstWhere(
              (b) => b.versionId == c.addonVersion!.id,
              orElse: () => VersionBenefitEntry(versionId: c.addonVersion!.id, frequency: '—'),
            );
            if (freq == '—' && vb2.frequency != '—') freq = vb2.frequency;
            if (freq != '—' && vb2.frequency != '—') freq = '$freq / ${vb2.frequency}';
          }
          final has = freq != '—';
          return Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(color: has ? AppTheme.lightGreen : Colors.grey.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(4)),
                child: Text(has ? freq : '—', style: TextStyle(fontSize: 10, color: has ? AppTheme.primaryGreen : AppTheme.greyText, fontWeight: has ? FontWeight.w500 : FontWeight.normal), textAlign: TextAlign.center),
              ),
            ),
          );
        }),
      ],
    ),
  );
}

class CompareSelectPage extends StatefulWidget {
  const CompareSelectPage({super.key});

  @override
  State<CompareSelectPage> createState() => _CompareSelectPageState();
}

class _CompareSelectPageState extends State<CompareSelectPage> {
  final Map<int, String?> _selections = {};
  final _addonCtrl = <int, String?>{};

  static const _jiaxiangPlans = [
    {'id': 'plan1', 'label': '计划1：特疗补充'},
    {'id': 'plan2', 'label': '计划2：高端补充'},
    {'id': 'plan3', 'label': '计划3：旗舰(内地)'},
    {'id': 'plan4', 'label': '计划4：旗舰(全球)'},
    {'id': 'plan5', 'label': '计划5：旗舰(尊享)'},
  ];

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(context).openDrawer()),
        title: const Text('选择版本对比'),
        actions: [
          if (_selections.length >= 2)
            TextButton(
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ComparePage(selections: Map.from(_selections))));
              },
              child: const Text('开始对比', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.lightGreen,
            child: Text('已选 ${_selections.length} 个版本（选 2~3 个）', style: const TextStyle(color: AppTheme.primaryGreen, fontSize: 14)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: repo.versions.length,
              itemBuilder: (context, index) {
                final v = repo.versions[index];
                final selected = _selections.containsKey(v.id);
                final isHuiXiang = v.name.contains('惠享') && !v.name.contains('加享');

                return Column(
                  children: [
                    CheckboxListTile(
                      title: Text(selected && _selections[v.id] != null ? '${v.name}+加享${_selections[v.id]}' : v.name),
                      subtitle: Text(v.targetAudience, style: const TextStyle(fontSize: 12)),
                      value: selected,
                      activeColor: AppTheme.primaryGreen,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            if (_selections.length < 3) {
                              _selections[v.id] = null;
                              _addonCtrl[v.id] = null;
                            }
                          } else {
                            _selections.remove(v.id);
                            _addonCtrl.remove(v.id);
                          }
                        });
                      },
                    ),
                    if (selected && isHuiXiang)
                      Padding(
                        padding: const EdgeInsets.only(left: 56, right: 16),
                        child: DropdownButtonFormField<String>(
                          key: ValueKey(_addonCtrl[v.id]),
                          decoration: const InputDecoration(labelText: '附加加享版（选填）', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                          initialValue: _addonCtrl[v.id],
                          items: [
                            const DropdownMenuItem(value: null, child: Text('不附加', style: TextStyle(fontSize: 13))),
                            ..._jiaxiangPlans.map((p) => DropdownMenuItem(value: p['id'], child: Text(p['label']!, style: const TextStyle(fontSize: 13)))),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _addonCtrl[v.id] = val;
                              _selections[v.id] = val;
                            });
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
