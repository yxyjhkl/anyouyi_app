import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../models/sales_assistant_models.dart';
import '../../theme/app_theme.dart';

class SalesAssistantPage extends StatefulWidget {
  const SalesAssistantPage({super.key});

  @override
  State<SalesAssistantPage> createState() => _SalesAssistantPageState();
}

class _SalesAssistantPageState extends State<SalesAssistantPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  SalesAssistantData? _parseData(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    try {
      return SalesAssistantData.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  ServiceManual _parseManual(Map<String, dynamic>? raw) {
    try {
      return ServiceManual.fromJson(raw ?? {});
    } catch (_) {
      return ServiceManual(versions: {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();
    final data = _parseData(repo.salesAssistantRaw);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(context).openDrawer()),
        title: const Text('销售助手'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: '分客群策略'),
            Tab(text: '话术速查'),
            Tab(text: 'DRG解读'),
            Tab(text: '异议处理'),
            Tab(text: '服务对比'),
            Tab(text: '彩页'),
            Tab(text: '转介话术'),
          ],
        ),
      ),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _CustomerTypesTab(data: data),
                _ScriptsTab(data: data),
                _DrgGuideTab(data: data),
                _ObjectionsTab(data: data),
                _ServiceComparisonTab(data: data, manual: _parseManual(repo.serviceManualRaw)),
                const _BrochuresTab(),
                _TransitionScriptsTab(data: data),
              ],
            ),
    );
  }
}

Color _parseColor(String hex) {
  final h = hex.replaceFirst('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Color? accentColor;
  const _InfoCard({required this.title, required this.child, this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        decoration: accentColor != null ? BoxDecoration(
          border: Border(left: BorderSide(color: accentColor!, width: 3)),
        ) : null,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: accentColor ?? AppTheme.primaryGreen)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _ExpandableText extends StatefulWidget {
  final String text;
  final int maxLines;
  const _ExpandableText({required this.text, this.maxLines = 4});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          maxLines: _expanded ? null : widget.maxLines,
          overflow: _expanded ? null : TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, color: AppTheme.darkText, height: 1.6),
        ),
        if (widget.text.length > 80) GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(_expanded ? '收起' : '展开全文', style: const TextStyle(fontSize: 13, color: AppTheme.primaryGreen)),
          ),
        ),
      ],
    );
  }
}

class _CustomerTypesTab extends StatelessWidget {
  final SalesAssistantData data;
  const _CustomerTypesTab({required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: [
        const _SectionHeader(title: '客群分类销售策略'),
        ...data.customerTypes.map((ct) => _buildTypeCard(context, ct)),
        const _SectionHeader(title: '优秀代理人案例'),
        ...data.topAgentCases.map((c) => _buildCaseCard(context, c)),
      ],
    );
  }

  Widget _buildTypeCard(BuildContext context, CustomerType ct) {
    final color = _parseColor(ct.color);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        decoration: BoxDecoration(border: Border(left: BorderSide(color: color, width: 3))),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                child: Text(ct.type, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15)),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(8)),
                child: Text('推荐: ${ct.recommendedProducts}', style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen, fontWeight: FontWeight.w500)),
              ),
            ]),
            const SizedBox(height: 8),
            Text('适用人群: ${ct.customerProfile}', style: const TextStyle(fontSize: 13, color: AppTheme.greyText)),
            const SizedBox(height: 6),
            Text('核心需求:', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ...ct.keyNeeds.map((n) => Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('• ', style: TextStyle(color: color)),
                Expanded(child: Text(n, style: const TextStyle(fontSize: 13, height: 1.4))),
              ]),
            )),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('推荐话术:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(ct.salesScript, style: const TextStyle(fontSize: 13, color: AppTheme.darkText, height: 1.5)),
                ],
              ),
            ),
            if (ct.defenseTips.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('防守TIPS:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.orange)),
              ...ct.defenseTips.map((t) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('问: ${t.question}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    Text('答: ${t.answer}', style: const TextStyle(fontSize: 13, color: AppTheme.greyText)),
                  ],
                ),
              )),
            ],
            if (ct.caseStudy != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(8)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('案例: ${ct.caseStudy!.name}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    if (ct.caseStudy!.age != null) Text('年龄: ${ct.caseStudy!.age}', style: const TextStyle(fontSize: 12)),
                    if (ct.caseStudy!.profile != null) Text('背景: ${ct.caseStudy!.profile}', style: const TextStyle(fontSize: 12)),
                    Text('策略: ${ct.caseStudy!.approach}', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCaseCard(BuildContext context, TopAgentCase c) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                child: Text(c.achievement, style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.w500)),
              ),
            ]),
            const SizedBox(height: 6),
            Text('做法: ${c.approach}', style: const TextStyle(fontSize: 13, height: 1.4)),
            const SizedBox(height: 4),
            Text(c.detail, style: const TextStyle(fontSize: 13, color: AppTheme.greyText, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

class _ScriptsTab extends StatelessWidget {
  final SalesAssistantData data;
  const _ScriptsTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final categories = data.scripts.map((s) => s.category).toSet().toList();
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: [
        const _SectionHeader(title: '话术速查（按场景）'),
        for (final cat in categories) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(cat, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.greyText)),
          ),
          for (final script in data.scripts.where((s) => s.category == cat))
            _buildScriptCard(context, script),
        ],
      ],
    );
  }

  Widget _buildScriptCard(BuildContext context, SalesScript s) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.scenario, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryGreen)),
            if (s.summary.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(s.summary, style: const TextStyle(fontSize: 13, color: AppTheme.greyText)),
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(8)),
              child: Text(s.content, style: const TextStyle(fontSize: 13, height: 1.6, color: AppTheme.darkText)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrgGuideTab extends StatelessWidget {
  final SalesAssistantData data;
  const _DrgGuideTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final drg = data.drgGuide;
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: [
        const _SectionHeader(title: 'DRG政策解读'),
        _InfoCard(title: '什么是DRG？', child: Text(drg.whatIsDRG, style: const TextStyle(fontSize: 13, height: 1.6))),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('背景数据', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.primaryGreen)),
                const SizedBox(height: 8),
                ...drg.backgroundData.map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('• ', style: TextStyle(color: AppTheme.primaryGreen)),
                    Expanded(child: Text(d, style: const TextStyle(fontSize: 13, height: 1.4))),
                  ]),
                )),
              ],
            ),
          ),
        ),
        _InfoCard(
          title: '对患者的影响',
          accentColor: Colors.orange,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: drg.impactOnPatients.map((d) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('⚠ ', style: TextStyle(fontSize: 13)),
                Expanded(child: Text(d, style: const TextStyle(fontSize: 13, height: 1.4))),
              ]),
            )).toList(),
          ),
        ),
        _InfoCard(
          title: '商业医疗险如何应对',
          accentColor: AppTheme.primaryGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: drg.howInsuranceHelps.map((d) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('✅ ', style: TextStyle(fontSize: 13)),
                Expanded(child: Text(d, style: const TextStyle(fontSize: 13, height: 1.4))),
              ]),
            )).toList(),
          ),
        ),
      ],
    );
  }
}

class _ObjectionsTab extends StatelessWidget {
  final SalesAssistantData data;
  const _ObjectionsTab({required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: [
        const _SectionHeader(title: '常见异议处理'),
        ...data.objections.map((o) => _buildObjectionCard(context, o)),
      ],
    );
  }

  Widget _buildObjectionCard(BuildContext context, Objection o) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.help_outline, size: 18, color: Colors.orange),
              const SizedBox(width: 6),
              Expanded(child: Text(o.question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
            ]),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
              child: Text(o.category, style: const TextStyle(fontSize: 12, color: AppTheme.greyText)),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('核心应对思路:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Text(o.keyPoint, style: const TextStyle(fontSize: 13, color: AppTheme.darkText)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ...o.responses.map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('→ ', style: TextStyle(color: AppTheme.primaryGreen)),
                Expanded(child: Text(r, style: const TextStyle(fontSize: 13, height: 1.4))),
              ]),
            )),
          ],
        ),
      ),
    );
  }
}

class _ServiceComparisonTab extends StatelessWidget {
  final SalesAssistantData data;
  final ServiceManual manual;
  const _ServiceComparisonTab({required this.data, required this.manual});

  @override
  Widget build(BuildContext context) {
    final versions = manual.versions.entries.toList();
    if (versions.isEmpty) return const _LoadingTab();
    return _ServiceComparisonBody(versions: versions);
  }
}

class _ServiceComparisonBody extends StatefulWidget {
  final List<MapEntry<String, VersionServiceManual>> versions;
  const _ServiceComparisonBody({required this.versions});
  @override
  State<_ServiceComparisonBody> createState() => _ServiceComparisonBodyState();
}

class _ServiceComparisonBodyState extends State<_ServiceComparisonBody>
    with SingleTickerProviderStateMixin {
  late TabController _verTabCtrl;

  @override
  void initState() {
    super.initState();
    _verTabCtrl = TabController(length: widget.versions.length, vsync: this);
  }

  @override
  void dispose() {
    _verTabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final versions = widget.versions;
    return Column(
      children: [
        Container(
          color: AppTheme.lightGreen,
          child: TabBar(
            controller: _verTabCtrl,
            isScrollable: true,
            labelColor: AppTheme.primaryGreen,
            unselectedLabelColor: AppTheme.greyText,
            indicatorColor: AppTheme.primaryGreen,
            tabs: versions.map((e) => Tab(text: e.key.replaceAll('加享版', '加享'))).toList(),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _verTabCtrl,
            children: versions.map((e) => _VersionServicePage(version: e.key, manual: e.value)).toList(),
          ),
        ),
      ],
    );
  }
}

class _VersionServicePage extends StatelessWidget {
  final String version;
  final VersionServiceManual manual;
  const _VersionServicePage({required this.version, required this.manual});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(manual.description, style: const TextStyle(fontSize: 13, color: AppTheme.greyText)),
        ),
        for (final scene in manual.serviceScene) ...[
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppTheme.primaryGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(scene.scene, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryGreen)),
          ),
          for (final s in scene.services) _buildServiceCard(context, s),
        ],
      ],
    );
  }

  Widget _buildServiceCard(BuildContext context, ManualService s) {
    return GestureDetector(
      onTap: () => _showDetail(context, s),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    if (s.content.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(s.content, style: const TextStyle(fontSize: 12, color: AppTheme.greyText), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(8)),
                child: Text(s.limit, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.primaryGreen)),
              ),
              const Icon(Icons.chevron_right, size: 18, color: AppTheme.greyText),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context, ManualService s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.85,
        expand: false,
        builder: (_, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text(s.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(8)),
                child: Text('使用次数: ${s.limit}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.primaryGreen)),
              ),
              if (s.content.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('服务内容', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(s.content, style: const TextStyle(fontSize: 14, height: 1.6)),
              ],
              if (s.standard.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('服务标准', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(s.standard, style: const TextStyle(fontSize: 14, height: 1.6)),
              ],
              if (s.condition.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('启动条件', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(s.condition, style: TextStyle(fontSize: 14, color: Colors.orange[800])),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingTab extends StatelessWidget {
  const _LoadingTab();
  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _BrochuresTab extends StatelessWidget {
  const _BrochuresTab({super.key});

  static const _brochureCount = 18;
  static const _imagesPerRow = 3;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _imagesPerRow,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.72,
      ),
      itemCount: _brochureCount,
      itemBuilder: (context, index) {
        final num = index + 1;
        return GestureDetector(
          onTap: () => _openViewer(context, num),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Image.asset(
                    'assets/images/product_brochures/$num.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  color: AppTheme.primaryGreen,
                  child: Text(
                    '彩页 ${index + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openViewer(BuildContext context, int startIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _BrochureViewer(startIndex: startIndex),
      ),
    );
  }
}

class _BrochureViewer extends StatelessWidget {
  final int startIndex;
  const _BrochureViewer({required this.startIndex});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('产品彩页')),
      body: PageView.builder(
        itemCount: _BrochuresTab._brochureCount,
        controller: PageController(initialPage: startIndex - 1),
        itemBuilder: (context, index) {
          final num = index + 1;
          return InteractiveViewer(
            minScale: 0.5,
            maxScale: 3.0,
            child: Center(
              child: Image.asset(
                'assets/images/product_brochures/$num.jpg',
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TransitionScriptsTab extends StatelessWidget {
  final SalesAssistantData data;
  const _TransitionScriptsTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final scripts = data.transitionScripts;
    if (scripts.isEmpty) {
      return const Center(child: Text('暂无转介话术数据', style: TextStyle(color: AppTheme.greyText)));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionHeader(title: 'E生保转介话术'),
        const SizedBox(height: 4),
        Text('已有百万医疗的客户，如何引导配置重疾险和寿险', style: TextStyle(fontSize: 13, color: AppTheme.greyText)),
        const SizedBox(height: 12),
        Row(children: [
          _filterChip('转重疾', Colors.orange),
          _filterChip('转寿险', Colors.blue),
          _filterChip('转组合', AppTheme.primaryGreen),
          _filterChip('专业建议', Colors.purple),
        ]),
        const SizedBox(height: 12),
        ...scripts.map((s) => _TransitionScriptCard(script: s)),
      ],
    );
  }

  Widget _filterChip(String label, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
    );
  }
}

class _TransitionScriptCard extends StatelessWidget {
  final TransitionScript script;
  const _TransitionScriptCard({required this.script});

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(script.scenarioType);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(border: Border(left: BorderSide(color: color, width: 3))),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(script.scenarioType, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(script.scenario, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            ]),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, size: 16, color: Colors.amber),
                  const SizedBox(width: 6),
                  Expanded(child: Text(script.summary, style: const TextStyle(fontSize: 12, color: AppTheme.darkText, height: 1.4))),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('推荐产品', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.greyText)),
                SizedBox(height: 2),
                Text('平安E生保+重疾+寿险组合', style: TextStyle(fontSize: 12, color: AppTheme.primaryGreen)),
              ])),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('适用场景', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.greyText)),
                SizedBox(height: 2),
                Text(script.useCase, style: TextStyle(fontSize: 12, color: AppTheme.darkText)),
              ])),
            ]),
            const SizedBox(height: 10),
            const Text('核心要点', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.greyText)),
            const SizedBox(height: 4),
            ...script.keyPoints.map((kp) => Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('• ', style: TextStyle(fontSize: 12, color: color)),
                Expanded(child: Text(kp, style: const TextStyle(fontSize: 12, color: AppTheme.darkText))),
              ]),
            )),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(6)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('话术全文', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.greyText)),
                  const SizedBox(height: 6),
                  Text(script.content, style: const TextStyle(fontSize: 13, color: AppTheme.darkText, height: 1.6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case '转重疾': return Colors.orange;
      case '转寿险': return Colors.blue;
      case '转组合': return AppTheme.primaryGreen;
      case '专业建议': return Colors.purple;
      default: return AppTheme.greyText;
    }
  }
}
