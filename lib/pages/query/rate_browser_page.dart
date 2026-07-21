import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../data/rate_query_engine.dart';
import '../../theme/app_theme.dart';

class RateBrowserPage extends StatefulWidget {
  const RateBrowserPage({super.key});

  @override
  State<RateBrowserPage> createState() => _RateBrowserPageState();
}

class _RateBrowserPageState extends State<RateBrowserPage> {
  final _engine = RateQueryEngine();
  bool _loaded = false;

  String _version = '';
  int _planIndex = 0;
  String _insuranceType = '有基本医疗保险';
  String _policyType = '首次投保';
  String _partType = '基本部分';
  String _gender = '男';
  final _ageController = TextEditingController(text: '30');

  RateQueryResult? _result;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_engine.loaded) {
      final repo = context.read<DataRepository>();
      _engine.loadFromData(repo.rates);
      final versions = _engine.getVersions();
      setState(() {
        _loaded = true;
        _version = versions.isNotEmpty ? versions[0] : '';
        _planIndex = 0;
      });
    }
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  int get _maxPlans {
    if (!_loaded) return 1;
    return _engine.planCount(_version);
  }

  void _doQuery() {
    final age = int.tryParse(_ageController.text);
    if (age == null || age < 0 || age > 120) {
      setState(() => _result = const RateQueryResult(error: '请输入有效年龄(0-120)'));
      return;
    }
    setState(() {
      _result = _engine.query(RateQueryParam(
        version: _version,
        age: age,
        gender: _version == '惠享版' ? _gender : null,
        planIndex: _planIndex,
        insuranceType: _insuranceType,
        policyType: _policyType,
        partType: _partType,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: const Text('费率查询')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final versions = _engine.getVersions();
    final showGender = _version == '惠享版';
    final showPart = ['易核版', '颐享版', '加享版'].contains(_version);
    final plans = List.generate(_maxPlans, (i) => '计划${['一','二','三','四','五'][i]}');

    return Scaffold(
      appBar: AppBar(title: const Text('费率查询')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('查询条件', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    _dropdown('版本', versions, _version, (v) {
                      setState(() {
                        _version = v;
                        _planIndex = 0;
                      });
                    }),
                    const SizedBox(height: 12),
                    _dropdown('计划', plans, plans[_planIndex], (v) {
                      setState(() => _planIndex = plans.indexOf(v));
                    }),
                    const SizedBox(height: 12),
                    if (showGender) ...[
                      _toggle('性别', ['男', '女'], _gender, (v) => setState(() => _gender = v)),
                      const SizedBox(height: 12),
                    ],
                    if (showPart) ...[
                      _toggle('保障类型', ['基本部分', '可选部分'], _partType, (v) => setState(() => _partType = v)),
                      const SizedBox(height: 12),
                    ],
                    _toggle('投保类型', ['首次投保', '续保'], _policyType, (v) => setState(() => _policyType = v)),
                    const SizedBox(height: 12),
                    _toggle('医疗保障', ['有基本医疗保险', '无基本医疗保险'], _insuranceType, (v) => setState(() => _insuranceType = v)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('年龄', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('岁', style: TextStyle(fontSize: 14, color: AppTheme.greyText)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [18, 30, 40, 50, 60].map((a) => ActionChip(
                        label: Text('$a岁', style: TextStyle(fontSize: 11, color: _ageController.text == '$a' ? Colors.white : AppTheme.darkText)),
                        backgroundColor: _ageController.text == '$a' ? AppTheme.primaryGreen : Colors.grey[100],
                        onPressed: () {
                          _ageController.text = '$a';
                          _doQuery();
                        },
                      )).toList(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _doQuery,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('查询费率', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_result != null) _buildResult(),
          ],
        ),
      ),
    );
  }

  Widget _dropdown(String label, List<String> items, String value, ValueChanged<String> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                items: items.map((v) => DropdownMenuItem(value: v, child: Text(v, style: const TextStyle(fontSize: 14)))).toList(),
                onChanged: (v) { if (v != null) onChanged(v); },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _toggle(String label, List<String> options, String value, ValueChanged<String> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: options.map((opt) {
                final selected = opt == value;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(opt),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primaryGreen : null,
                        borderRadius: options[0] == opt
                            ? const BorderRadius.only(topLeft: Radius.circular(7), bottomLeft: Radius.circular(7))
                            : const BorderRadius.only(topRight: Radius.circular(7), bottomRight: Radius.circular(7)),
                      ),
                      child: Text(
                        opt.replaceAll('有基本医疗保险', '有医保').replaceAll('无基本医疗保险', '无医保').replaceAll('首次投保', '新保'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: selected ? Colors.white : AppTheme.darkText,
                          fontWeight: selected ? FontWeight.w600 : null,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final r = _result!;
    return GestureDetector(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: '版本：$_version\n${r.tableLabel ?? ''}\n每年保费：¥${r.rate?.toInt() ?? '—'}\n年缴'));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已复制费率信息'), duration: Duration(seconds: 1), behavior: SnackBarBehavior.floating));
      },
      child: Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: r.error != null ? Colors.red.shade200 : AppTheme.primaryGreen.withValues(alpha: 0.3)),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: r.error != null
            ? Column(
                children: [
                  Icon(Icons.error_outline, color: Colors.red.shade400, size: 28),
                  const SizedBox(height: 8),
                  Text(r.error!, style: TextStyle(color: Colors.red.shade700, fontSize: 14)),
                ],
              )
            : Column(
                children: [
                  const Text('每年保费', style: TextStyle(fontSize: 13, color: AppTheme.greyText)),
                  const SizedBox(height: 6),
                  Text('¥${r.rate!.toInt()}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
                  const SizedBox(height: 8),
                  Text(r.tableLabel ?? '', style: const TextStyle(fontSize: 13, color: AppTheme.greyText)),
                ],
              ),
      ),
      ),
    );
  }
}
