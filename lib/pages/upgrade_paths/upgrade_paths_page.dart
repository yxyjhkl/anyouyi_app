import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../models/upgrade_path.dart';
import '../../theme/app_theme.dart';
import '../home/version_detail_page.dart';

class UpgradePathsPage extends StatelessWidget {
  const UpgradePathsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();
    final paths = repo.upgradePaths;

    return Scaffold(
      appBar: AppBar(title: const Text('升级路径')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              const Icon(Icons.lightbulb, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              Expanded(child: Text('从基础保障到全面高端，3 条升级路径满足不同客户需求', style: TextStyle(fontSize: 13, color: AppTheme.primaryGreen))),
            ]),
          ),
          const SizedBox(height: 16),
          ...paths.asMap().entries.map((e) => _buildPath(context, e.key, e.value, repo)),
        ],
      ),
    );
  }

  Widget _buildPath(BuildContext context, int idx, UpgradePath path, DataRepository repo) {
    final colors = [AppTheme.primaryGreen, Colors.orange, Colors.blue];
    final color = colors[idx % colors.length];
    final icons = [Icons.trending_up, Icons.health_and_safety, Icons.add_circle_outline];
    final icon = icons[idx % icons.length];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color)),
              const SizedBox(width: 10),
              Expanded(child: Text(path.pathName.replaceFirst(RegExp(r'路径[一二三]：[^]*?（'), '路径${_numChar(idx)}：').replaceFirst('）', ''), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
            ]),
            const SizedBox(height: 4),
            Text(path.description, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            const SizedBox(height: 16),
            ...List.generate(path.steps.length, (i) {
              final step = path.steps[i];
              final version = step.versionId != null ? repo.getVersionById(step.versionId!) : null;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Column(
                        children: [
                          Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                            child: Center(child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                          ),
                          if (i < path.steps.length - 1)
                            Expanded(child: Container(width: 2, color: color.withValues(alpha: 0.3))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: version != null ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => VersionDetailPage(version: version))) : null,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: 0.15))),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                                  child: Text(step.action, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500)),
                                ),
                                const Spacer(),
                                Icon(Icons.arrow_forward_ios, size: 12, color: color),
                              ]),
                              const SizedBox(height: 8),
                              if (version != null) Text(version.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                              if (step.baseVersionId != null && step.addonVersionId != null) ...[
                                Text(
                                  '${repo.getVersionById(step.baseVersionId!)?.name ?? ''} + ${repo.getVersionById(step.addonVersionId!)?.name ?? ''}',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(step.newServices ?? step.description ?? '', style: const TextStyle(fontSize: 12, height: 1.4)),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4)),
                                child: Text(step.audience, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _numChar(int i) {
    return ['一', '二', '三'][i % 3];
  }
}
