import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import '../../data/data_repository.dart';
import '../../data/proposal_calculator.dart';
import '../../data/rate_query_engine.dart';
import '../../models/version.dart';
import '../../models/version_directory.dart';
import '../../theme/app_theme.dart';

class ProposalPage extends StatefulWidget {
  const ProposalPage({super.key});

  @override
  State<ProposalPage> createState() => _ProposalPageState();
}

class _ProposalPageState extends State<ProposalPage> {
  final _screenshotController = ScreenshotController();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  String? _selectedVersionId;
  String? _selectedPlan;
  bool _addJiaxiang = false;
  List<int?> _members = [null];
  int _familyCount = 1;
  final _agentNameCtl = TextEditingController();
  final _agentPhoneCtl = TextEditingController();
  bool _generated = false;
  String _copyText = '';

  static final _ages = List.generate(83, (i) => i + 18);

  static const _jiaxiangPlans = [
    {'id': 'plan1', 'label': '计划1：特疗补充', 'desc': 'CAR-T+质重+特药+院外药'},
    {'id': 'plan2', 'label': '计划2：高端补充', 'desc': '+高级陪诊/手术安排/一码直付'},
    {'id': 'plan3', 'label': '计划3：旗舰补充(内地)', 'desc': '+门诊+全球急难+海外药'},
    {'id': 'plan4', 'label': '计划4：旗舰补充(全球)', 'desc': '+海外就医/高端直付'},
    {'id': 'plan5', 'label': '计划5：旗舰补充(全球尊享)', 'desc': '全面保障'},
  ];


  @override
  void dispose() {
    _agentNameCtl.dispose();
    _agentPhoneCtl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DataRepository>();
    final versions = repo.versions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('产品建议书'),
        actions: _generated ? [
          IconButton(icon: const Icon(Icons.content_copy), tooltip: '复制文字', onPressed: _copyTextToClipboard),
          IconButton(icon: const Icon(Icons.edit), tooltip: '返回修改', onPressed: () => setState(() { _generated = false; _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut); })),
          IconButton(icon: const Icon(Icons.save_alt), onPressed: _saveToGallery),
          IconButton(icon: const Icon(Icons.share), onPressed: _share),
        ] : null,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (!_generated && _selectedVersionId == null)
              _buildGuidanceCard(),
            _buildForm(versions),
            if (_generated) ...[
              const SizedBox(height: 16),
              Screenshot(
                controller: _screenshotController,
                child: _buildProposal(repo, versions),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildForm(List<InsuranceVersion> versions) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('填写信息', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: '选择产品', border: OutlineInputBorder()),
                items: versions.map((v) => DropdownMenuItem(value: v.id.toString(), child: Text(v.name))).toList(),
                onChanged: (v) => setState(() { _selectedVersionId = v; _selectedPlan = null; _addJiaxiang = false; }),
                validator: (v) => v == null ? '请选择产品' : null,
              ),
              if (_jiaxiangStandalone(versions)) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: '选择加享计划', border: OutlineInputBorder()),
                  items: _jiaxiangPlans.map((p) => DropdownMenuItem(value: p['id'], child: Text('${p['label']} — ${p['desc']}', style: const TextStyle(fontSize: 13)))).toList(),
                  onChanged: (v) => setState(() => _selectedPlan = v),
                  validator: (v) => v == null ? '请选择计划' : null,
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                  child: Row(children: [
                    const Icon(Icons.info_outline, size: 16, color: Colors.amber),
                    const SizedBox(width: 6),
                    Expanded(child: Text('早期E生保（代码1020/1056/2612）可单独投保加享', style: TextStyle(fontSize: 11, color: Colors.amber[800]))),
                  ]),
                ),
              ],
              if (_huiXiangWithJiaxing(versions)) ...[
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('附加加享版', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('补充特药/CAR-T/高端服务等保障'),
                  value: _addJiaxiang,
                  activeThumbColor: AppTheme.primaryGreen,
                  onChanged: (v) => setState(() { _addJiaxiang = v; if (!v) _selectedPlan = null; }),
                  contentPadding: EdgeInsets.zero,
                ),
                if (_addJiaxiang) ...[
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: '选择加享计划', border: OutlineInputBorder()),
                    items: _jiaxiangPlans.map((p) => DropdownMenuItem(value: p['id'], child: Text('${p['label']} — ${p['desc']}', style: const TextStyle(fontSize: 13)))).toList(),
                    onChanged: (v) => setState(() => _selectedPlan = v),
                    validator: (v) => v == null ? '请选择计划' : null,
                  ),
                ],
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                key: ValueKey(_familyCount),
                decoration: const InputDecoration(labelText: '家庭成员被保人数', border: OutlineInputBorder()),
                initialValue: _familyCount,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1人（费率因子×1）')),
                  DropdownMenuItem(value: 2, child: Text('2人（费率因子×0.95）')),
                  DropdownMenuItem(value: 3, child: Text('3人（费率因子×0.9）')),
                  DropdownMenuItem(value: 4, child: Text('4人及以上（费率因子×0.85）')),
                ],
                onChanged: (v) {
                  setState(() {
                    _familyCount = v ?? 1;
                    _members = List.filled(_familyCount, _members.isNotEmpty ? _members[0] : null);
                  });
                },
              ),
              const SizedBox(height: 12),
              if (_familyCount == 1)
                DropdownButtonFormField<int?>(
                  key: ValueKey(_members[0]),
                  decoration: const InputDecoration(labelText: '客户年龄', border: OutlineInputBorder()),
                  items: [const DropdownMenuItem<int?>(value: null, child: Text('请选择')), ..._ages.map((a) => DropdownMenuItem<int?>(value: a, child: Text('$a岁')))],
                  initialValue: _members[0],
                  onChanged: (v) => setState(() => _members[0] = v),
                  validator: (v) => v == null ? '请选择年龄' : null,
                ),
              if (_familyCount > 1)
                ExpansionTile(
                  initiallyExpanded: true,
                  title: const Text('家庭成员信息', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  subtitle: Text('${_familyCount}位被保人 · 费率因子×${ProposalCalculator.familyFactor(_familyCount).toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                  children: [
                    for (int i = 0; i < _familyCount; i++)
                      Padding(
                        padding: EdgeInsets.only(bottom: i < _familyCount - 1 ? 12 : 8),
                        child: DropdownButtonFormField<int?>(
                          key: ValueKey(i < _members.length ? _members[i] : null),
                          decoration: InputDecoration(labelText: '成员${i + 1}年龄', border: const OutlineInputBorder()),
                          items: [const DropdownMenuItem<int?>(value: null, child: Text('请选择')), ..._ages.map((a) => DropdownMenuItem<int?>(value: a, child: Text('$a岁')))],
                          initialValue: i < _members.length ? _members[i] : null,
                          onChanged: (v) => setState(() { if (i < _members.length) _members[i] = v; }),
                          validator: (v) => v == null ? '请选择年龄' : null,
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _agentNameCtl,
                decoration: const InputDecoration(labelText: '业务员姓名（选填）', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _agentPhoneCtl,
                decoration: const InputDecoration(labelText: '业务员电话（选填）', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: _doGenerate,
                  child: const Text('生成建议书', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuidanceCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.primaryGreen.withValues(alpha: 0.08), AppTheme.lightGreen]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          const Icon(Icons.description_outlined, size: 32, color: AppTheme.primaryGreen),
          const SizedBox(height: 8),
          const Text('产品建议书', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
          const SizedBox(height: 4),
          Text('选择产品，填写客户年龄，即可一键生成精美的保费建议书', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.save_alt, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text('支持保存到相册和分享', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }

  void _doGenerate() {
    if (_formKey.currentState!.validate() && _members.every((a) => a != null)) {
      setState(() => _generated = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });
    }
  }

  Future<void> _saveToGallery() async {
    try {
      final bytes = await _screenshotController.capture(pixelRatio: 3.0);
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/产品建议书.png');
      await file.writeAsBytes(bytes);
      await Gal.putImage(file.path);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已保存到相册')));
      }
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('保存失败')));
    }
  }

  Future<void> _share() async {
    try {
      final bytes = await _screenshotController.capture(pixelRatio: 3.0);
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/产品建议书.png');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: '平安E生保产品建议书',
        ),
      );
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('分享失败')));
    }
  }

  void _copyTextToClipboard() {
    Clipboard.setData(ClipboardData(text: _copyText));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('已复制建议书文字'),
      duration: Duration(seconds: 1),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Widget _buildProposal(DataRepository repo, List<InsuranceVersion> versions) {
    final engine = RateQueryEngine()..loadFromData(repo.rates);
    final version = versions.firstWhere((v) => v.id.toString() == _selectedVersionId);
    final dir = repo.getDirectoryByVersionId(version.id);
    final planInfo = (_selectedPlan != null) ? _jiaxiangPlans.firstWhere((p) => p['id'] == _selectedPlan) : null;
    final planId = planInfo?['id'];
    final planLabel = planInfo?['label'];
    final isJx = _huiXiangWithJiaxing(versions) && _addJiaxiang && planInfo != null;
    final memberAges = _members.where((a) => a != null).map((a) => a!).toList();
    final calc = ProposalCalculator.calculate(
      engine: engine,
      versionName: version.name,
      isJx: isJx,
      planId: planId,
      memberAges: memberAges,
      familyCount: memberAges.length,
    );

    final sb = StringBuffer();
    sb.writeln('E生保·${isJx ? '${version.name}+加享${planLabel ?? ''}' : (planInfo != null ? '加享${planLabel ?? ''}' : version.name)}');
    sb.writeln('产品建议书');
    sb.writeln();
    for (int i = 0; i < memberAges.length; i++) {
      sb.writeln('成员${i + 1}（${memberAges[i]}岁）：${calc.rateAfter != null ? '$calc.rateAfter元' : ''}');
    }
    if (isJx && calc.baseAfter != null && calc.rateAfter != null) {
      sb.writeln('合计首年保费：${calc.baseAfter! + calc.rateAfter!}元');
    } else if (calc.rateAfter != null) {
      sb.writeln('首年保费：${calc.rateAfter}元');
    }
    _copyText = sb.toString();

    return Container(
      width: 380,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(version, planInfo: planInfo, isCombo: isJx),
          const Divider(height: 24),
          _section('缴费情况', _buildPremiumRows(calc: calc, baseVersion: isJx ? version : null, isJx: isJx, planLabel: planLabel, ages: memberAges)),
          const SizedBox(height: 12),
          if (isJx) ...[
            _section('保险责任', [
              _row('年度给付限额', '400万'),
              _row('一般医疗', '住院医疗、特殊门诊、门诊手术、住院前后门急诊'),
              _row('特定疾病医疗', '120种特定疾病'),
              _row('质子重离子', '100%赔付，年度限额400万'),
              _row('恶性肿瘤特药', 'CAR-T/国内特药/海外特药全覆盖'),
              _row('院外药械', '不限疾病、不限清单、不限住院门诊'),
              _row('基因检测', '特药靶向检测不限次（加享承担）'),
            ]),
            const SizedBox(height: 12),
             _section('特色亮点', [
              _row('免赔额', '1万（多档可选）'),
              _row('药品目录', 'NMPA批准目录 + 特药/CAR-T/院外药'),
              _row('医院范围', '${dir?.hospitalType ?? '二级及以上定点医院普通部'} + ${_jiaxiangHospital(planId ?? '')}'),
              _row('保障区域', '${dir?.coverageRegion ?? '中国内地'}（加享：${_jiaxiangRegion(planId ?? '')}）'),
              _row('保证续保', '惠享：20年保证续保 | 加享：1年期不保证续保'),
              _row('增值服务', '${version.featuredService} + 加享${planLabel ?? ''}'),
            ]),
            const SizedBox(height: 12),
            _section('加享补充保障（${planLabel ?? ''}）', _jiaxiangResponsibility(planId ?? '')),
          ] else if (planInfo != null) ...[
            _section('加享保险责任', _jiaxiangResponsibility(planId ?? '')),
            const SizedBox(height: 12),
            _section('加享特色亮点', [
              _row('免赔额', '1万'),
              _row('药品目录', dir?.drugsSummary ?? '特药+CAR-T+院外药'),
              _row('医院范围', _jiaxiangHospital(planId ?? '')),
              _row('保障区域', _jiaxiangRegion(planId ?? '')),
              _row('增值服务', version.featuredService),
            ]),
          ] else ...[
            _section('保险责任', [
              _row('年度给付限额', _getAnnualLimit(version.name)),
              _row('一般医疗', '住院医疗、特殊门诊、门诊手术、住院前后门急诊'),
              _row('特定疾病医疗', '120种特定疾病医疗保障'),
              _row('质子重离子', '100%赔付，年度限额400万'),
              _row('恶性肿瘤特药', _hasCancerDrug(dir) ? '涵盖CAR-T等先进特药' : '—'),
            ]),
            const SizedBox(height: 12),
            _section('特色亮点', [
              _row('免赔额', _getDeductible(version.name)),
              _row('药品目录', dir?.drugsSummary ?? '一般药械目录'),
              _row('医院范围', dir?.hospitalType ?? '二级及以上公立医院普通部'),
              _row('保障区域', dir?.coverageRegion.isNotEmpty == true ? dir!.coverageRegion : '中国内地'),
              _row('增值服务', version.featuredService),
            ]),
          ],
          const SizedBox(height: 12),
          _section('医健服务', _getServices(isJx ? (planId ?? '') : version.name)),
          const SizedBox(height: 12),
          _section('投保须知', [
            _row('等待期', dir?.waitingPeriod.isNotEmpty == true ? dir!.waitingPeriod : '30天'),
            _row('犹豫期', dir?.trialPeriod.isNotEmpty == true ? dir!.trialPeriod : '15天'),
            _row('保险期间', '1年'),
            _row('续保', isJx ? '惠享：20年保证续保\n加享：1年期不保证续保（需每年重新核保）' : (planInfo != null ? '1年期，不保证续保（需每年重新核保）' : (dir?.guaranteedRenewal ?? '—'))),
            _row('保障区域', isJx ? '惠享：${dir?.coverageRegion ?? '中国内地'} | 加享：${_jiaxiangRegion(planId ?? '')}' : (planInfo != null ? _jiaxiangRegion(planId ?? '') : (dir?.coverageRegion.isNotEmpty == true ? dir!.coverageRegion : '中国内地'))),
          ]),
          if (planInfo != null && !isJx) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.amber.withValues(alpha: 0.2))),
              child: Text('提示：早期E生保（代码1020/1056/2612）可单独投保加享', style: TextStyle(fontSize: 11, color: Colors.amber[800])),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8)),
            child: Column(
              children: [
                _infoRow('业务员', _agentNameCtl.text),
                const SizedBox(height: 4),
                _infoRow('电话', _agentPhoneCtl.text),
                const SizedBox(height: 4),
                _infoRow('报案电话', '95511'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Center(child: Text('愿您和家人健康平安，生活无忧。\n风雨路上，平安与您同行。', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppTheme.primaryGreen, fontStyle: FontStyle.italic, height: 1.6))),
        ],
      ),
    );
  }

  Widget _header(InsuranceVersion version, {Map<String, String>? planInfo, bool isCombo = false}) {
    final planLabel = planInfo?['label'] ?? '';
    String label;
    if (isCombo) {
      label = 'E生保·${version.name}+加享$planLabel';
    } else if (planInfo != null) {
      label = 'E生保·加享$planLabel';
    } else {
      label = 'E生保·${version.name}';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(4)),
              child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text('产品建议书', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
        const SizedBox(height: 4),
        Text('${version.insuranceProduct}（${version.versionDate}）', style: const TextStyle(fontSize: 11, color: AppTheme.greyText)),
      ],
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(4)),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryGreen)),
        ),
        const SizedBox(height: 6),
        ...rows,
      ],
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: bold ? 90 : 90, child: Text(label, style: TextStyle(fontSize: 12, color: bold ? AppTheme.primaryGreen : AppTheme.greyText, fontWeight: bold ? FontWeight.w600 : FontWeight.normal))),
          Expanded(child: Text(value, style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.w600 : FontWeight.w500, color: AppTheme.darkText))),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(width: 70, child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.greyText))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.darkText))),
      ],
    );
  }

  bool _jiaxiangStandalone(List<InsuranceVersion> versions) {
    if (_selectedVersionId == null) return false;
    final v = versions.where((v) => v.id.toString() == _selectedVersionId).firstOrNull;
    return v != null && v.name.contains('加享');
  }

  bool _huiXiangWithJiaxing(List<InsuranceVersion> versions) {
    if (_selectedVersionId == null) return false;
    final v = versions.where((v) => v.id.toString() == _selectedVersionId).firstOrNull;
    return v != null && v.name.contains('惠享') && !v.name.contains('加享');
  }

  List<Widget> _buildPremiumRows({required ProposalCalculation calc, required InsuranceVersion? baseVersion, required bool isJx, required String? planLabel, required List<int> ages}) {
    final rows = <Widget>[];

    if (ages.length > 1) {
      rows.add(_row('家庭费率因子', '×${calc.factor.toStringAsFixed(2)}（${ages.length}人）', bold: true));
      for (int i = 0; i < ages.length; i++) {
        rows.add(_row('成员${i + 1}（${ages[i]}岁）', calc.rates[i] != null ? '¥${(calc.rates[i]!).toStringAsFixed(0)}元' : '—'));
      }
      rows.add(const SizedBox(height: 4));
    }

    if (isJx && baseVersion != null) {
      rows.add(_row('基础产品', '${baseVersion.name}（${baseVersion.insuranceProduct}）'));
      if (calc.baseAfter != null) rows.add(_row('基础首年保费', '¥${calc.baseAfter}元'));
      rows.add(_row('加享计划', planLabel ?? ''));
      if (calc.rateAfter != null) rows.add(_row('加享首年保费', '¥${calc.rateAfter}元'));
      if (calc.baseAfter != null && calc.rateAfter != null) rows.add(_row('合计首年保费', '¥${(calc.baseAfter! + calc.rateAfter!).toStringAsFixed(0)}元', bold: true));
      if (calc.baseRenewalAfter != null && calc.renewalAfter != null) rows.add(_row('合计续保保费', '¥${(calc.baseRenewalAfter! + calc.renewalAfter!).toStringAsFixed(0)}元/年', bold: true));
    } else if (isJx) {
      rows.add(_row('加享计划', planLabel ?? ''));
      if (calc.rateAfter != null) rows.add(_row('加享首年保费', '¥${calc.rateAfter}元'));
      if (calc.renewalAfter != null) rows.add(_row('加享续保保费', '¥${calc.renewalAfter}元/年'));
      rows.add(_row('提示', '独立主险，可单独购买。搭配惠享版保费另计', bold: true));
    } else {
      if (ages.length == 1) {
        rows.add(_row('投保年龄', '${ages[0]}岁'));
      }
      if (calc.rateAfter != null) rows.add(_row('首年保费', '¥${calc.rateAfter}元'));
      if (calc.renewalAfter != null) rows.add(_row('续保保费', '¥${calc.renewalAfter}元/年'));
      rows.add(_row('缴费方式', '年缴'));
    }

    return rows;
  }

  // --- 加享 specific helpers ---

  String _jiaxiangHospital(String planId) {
    switch (planId) {
      case 'plan1': return '二级及以上医保定点医院普通部';
      case 'plan2': return '二级及以上医保定点医院含特需部/国际部（不含普通部）';
      case 'plan3':
      case 'plan4':
      case 'plan5': return '含普通部及特需部/国际部';
      default: return '二级及以上公立医院';
    }
  }

  String _jiaxiangRegion(String planId) {
    switch (planId) {
      case 'plan1':
      case 'plan2':
      case 'plan3': return '中国内地';
      case 'plan4': return '含港澳台/全球不含美国';
      case 'plan5': return '全球';
      default: return '中国内地';
    }
  }

  List<Widget> _jiaxiangResponsibility(String planId) {
    final common = [
      _row('CAR-T细胞疗法', '年度限额200万'),
      _row('质子重离子医疗', '100%赔付，年度限额400万'),
      _row('恶性肿瘤特药', '涵盖国内特药+海外特药'),
      _row('特药靶向检测', '不限次'),
      _row('院外药械报销', '不限次'),
    ];
    if (planId == 'plan1') return common;

    final advanced = [
      ...common,
      _row('高端门诊预约', '指定专家门诊预约（1次/年）'),
      _row('高端陪诊', '专车接送+全程陪同（1次/年）'),
      _row('手术安排', '指定手术医生安排（1次/年）'),
      _row('一码直付', '特药/特疗直接结算'),
      _row('上门康复护理', '术后居家康复护理（1次/住院）'),
    ];
    if (planId == 'plan2') return advanced;

    return [
      ...advanced,
      _row('门诊医疗', '含普通门诊（年度限额45次）'),
      _row('音视频问诊', '不限次，可开处方'),
      _row('全球急难援助', '不限次'),
      _row('海外就医协助', '海外医院预约+安排'),
      _row('海外书面咨询', '海外专家二次诊疗（1次/年）'),
      _row('臻享高端陪诊', '豪华专车+健康礼包（1次/年）'),
      _row('高端医疗直付', '网络医院直接结算'),
      _row('康复门诊+住院协助', '康复全流程服务'),
    ];
  }

  List<Widget> _getServices(String key) {
    if (key.contains('plan')) {
      return [
        _row('就医绿通', '重疾绿色通道'),
        if (key == 'plan1') _row('特药申请', '国内+海外特药申请及直付'),
        if (key == 'plan2' || key == 'plan3' || key == 'plan4' || key == 'plan5') ...[
          _row('垫付服务', '一码直付/住院费用垫付'),
          _row('陪诊服务', '高端陪诊/专属陪诊'),
        ],
        _row('健康管理', '不限次图文问诊、健康咨询'),
      ];
    }
    return [
      _row('就医绿通', '罹患重疾可享就医绿色通道'),
      _row('垫付服务', key.contains('颐享') || key.contains('尊享') ? '住院费用垫付' : '—'),
      _row('健康管理', '不限次图文问诊、健康咨询'),
    ];
  }

  String _getAnnualLimit(String name) {
    if (name.contains('惠享')) return '400万';
    if (name.contains('悦享')) return '400万';
    if (name.contains('尊享')) return '600万';
    if (name.contains('颐享')) return '800万';
    if (name.contains('加享')) return '400万';
    return '400万';
  }

  String _getDeductible(String name) {
    if (name.contains('惠享')) return '1万（多档可选）';
    if (name.contains('悦享')) return '0/5000/1万/2万可选';
    if (name.contains('尊享')) return '0/1万可选';
    if (name.contains('颐享')) return '0/1万可选';
    if (name.contains('加享')) return '1万';
    return '1万';
  }

  bool _hasCancerDrug(VersionDirectory? dir) => dir?.cancerDrugList ?? false;
}
