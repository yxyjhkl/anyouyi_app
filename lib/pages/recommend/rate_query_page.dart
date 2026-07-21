import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/data_repository.dart';
import '../../theme/app_theme.dart';

class RateQueryPage extends StatefulWidget {
  const RateQueryPage({super.key});

  @override
  State<RateQueryPage> createState() => _RateQueryPageState();
}

class _RateQueryPageState extends State<RateQueryPage> {
  String? _selectedVersionName;
  int? _selectedAge;
  String? _selectedGender;

  static final _ages = List.generate(60, (i) => i + 18);
  static const _genders = ['男', '女'];

  String? _rateResult;

  void _lookupRate(DataRepository repo) {
    if (_selectedVersionName == null || _selectedAge == null || _selectedGender == null) return;

    final rates = repo.rates;
    final rateKey = _selectedVersionName!.replaceAll(RegExp(r'-计划\d.*'), '');
    final versionRates = rates[rateKey] as List<dynamic>?;

    if (versionRates == null || versionRates.isEmpty) {
      setState(() => _rateResult = '暂无比率数据');
      return;
    }

    final table = versionRates[0] as List<dynamic>;
    String? found;
    for (final row in table) {
      final ageStr = row['age'] as String;
      final values = row['values'] as List<dynamic>;
      if (_ageMatches(ageStr, _selectedAge!) && values.length >= 2) {
        final isFirstHalf = _selectedGender == '男';
        final val = values[isFirstHalf ? 0 : 1];
        found = isFirstHalf ? '男性：¥${val}元/年' : '女性：¥${val}元/年';
        break;
      }
    }

    setState(() => _rateResult = found ?? '未找到该年龄费率数据');
  }

  bool _ageMatches(String ageStr, int age) {
    if (ageStr.contains('-')) {
      final parts = ageStr.split('-');
      final low = int.tryParse(parts[0]) ?? 0;
      final high = int.tryParse(parts[1]) ?? 999;
      return age >= low && age <= high;
    }
    final single = int.tryParse(ageStr) ?? -1;
    return single == age;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('费率查询')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('选择版本', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Consumer<DataRepository>(
                  builder: (context, repo, child) {
                    return DropdownButtonFormField<String>(
                      key: ValueKey(_selectedVersionName),
                      initialValue: _selectedVersionName,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: repo.versions.map((v) => DropdownMenuItem(value: v.name, child: Text(v.name))).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedVersionName = val;
                          _rateResult = null;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Text('选择年龄', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  key: ValueKey(_selectedAge),
                  initialValue: _selectedAge,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  items: _ages.map((a) => DropdownMenuItem(value: a, child: Text('$a岁'))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedAge = val;
                      _rateResult = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                const Text('性别', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey(_selectedGender),
                  initialValue: _selectedGender,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedGender = val;
                      _rateResult = null;
                    });
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedVersionName != null && _selectedAge != null && _selectedGender != null
                        ? () => _lookupRate(context.read<DataRepository>())
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      disabledBackgroundColor: Colors.grey.withValues(alpha: 0.2),
                    ),
                    child: const Text('查询费率', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
                if (_rateResult != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_selectedVersionName ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        Text('${_selectedAge}岁 · ${_selectedGender}', style: const TextStyle(color: AppTheme.greyText, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(_rateResult!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
