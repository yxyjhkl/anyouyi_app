import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/version.dart';
import '../../models/benefit.dart';
import '../../data/data_repository.dart';
import '../pdf/pdf_viewer_page.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class VersionDetailPage extends StatefulWidget {
  final InsuranceVersion version;
  const VersionDetailPage({super.key, required this.version});

  @override
  State<VersionDetailPage> createState() => _VersionDetailPageState();
}

class _VersionDetailPageState extends State<VersionDetailPage> {
  final _screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();
    final benefits = repo.getBenefitsByVersionId(widget.version.id);
    final grouped = <String, List<Benefit>>{};
    for (final b in benefits) {
      grouped.putIfAbsent(b.scenario, () => []);
      grouped[b.scenario]!.add(b);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.version.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _openPdf(context),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _share,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Screenshot(
          controller: _screenshotController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              for (final entry in grouped.entries) ...[
                _buildScenarioSection(entry.key, entry.value, repo),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(widget.version.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InfoRow(label: '对应产品', value: widget.version.insuranceProduct),
          InfoRow(label: '手册版本', value: widget.version.versionDate),
          InfoRow(label: '服务场景', value: widget.version.scenarios),
          InfoRow(label: '权益项数', value: '${widget.version.benefitCount}项'),
          if (widget.version.featuredService.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.lightGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.star, color: AppTheme.primaryGreen, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(widget.version.featuredService, style: const TextStyle(fontSize: 13))),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openPdf(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PdfViewerPage(),
      ),
    );
  }

  Widget _buildScenarioSection(String scenario, List<Benefit> benefits, DataRepository repo) {
    const iconMap = {'院前就医': Icons.local_hospital, '院中治疗': Icons.healing, '院后康复': Icons.restore, '健康管理': Icons.favorite};
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: AppTheme.lightGreen,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(iconMap[scenario] ?? Icons.circle, size: 18, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(scenario, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryGreen)),
              ],
            ),
          ),
          ...benefits.map((b) {
            final vb = b.versionBenefits.firstWhere((v) => v.versionId == widget.version.id);
            final provider = repo.getProvider(b.serviceName);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.1))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.serviceName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        if (provider != null)
                          Text(provider, style: const TextStyle(fontSize: 11, color: AppTheme.greyText)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: vb.frequency == '—' ? Colors.grey.withValues(alpha: 0.1) : AppTheme.lightGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      vb.frequency,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: vb.frequency == '—' ? AppTheme.greyText : AppTheme.primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _share() async {
    try {
      final bytes = await _screenshotController.capture(pixelRatio: 3.0);
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${widget.version.name}.png');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: '${widget.version.name} - 安有医权益',
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('分享失败')),
        );
      }
    }
  }
}
