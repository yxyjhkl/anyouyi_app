import 'dart:convert';
import 'package:flutter/services.dart';

class RateQueryParam {
  final String version;
  final int age;
  final String? gender;
  final int planIndex;
  final String insuranceType;
  final String policyType;
  final String partType;

  const RateQueryParam({
    required this.version,
    required this.age,
    this.gender,
    this.planIndex = 0,
    this.insuranceType = '有基本医疗保险',
    this.policyType = '首次投保',
    this.partType = '基本部分',
  });
}

class RateQueryResult {
  final num? rate;
  final String? tableLabel;
  final String? error;

  const RateQueryResult({this.rate, this.tableLabel, this.error});
}

class RateQueryEngine {
  static const _versionOrder = [
    '惠享版',
    '悦享版',
    '尊享版',
    '尊享易核版',
    '易核版',
    '加享版',
    '颐享版',
  ];

  static const _planLabels = ['一', '二', '三', '四', '五'];
  static const _insuranceWithIndex = 0;
  static const _insuranceWithoutIndex = 1;
  static const _valuesPerPlan = 2;

  Map<String, dynamic>? _rates;

  bool get loaded => _rates != null;

  Future<void> load() async {
    final str = await rootBundle.loadString('assets/data/rates/rates.json');
    final decoded = json.decode(str);
    _rates = decoded is Map<String, dynamic> ? decoded : null;
  }

  void loadFromData(Map<String, dynamic> rates) {
    _rates = rates;
  }

  List<String> get versions => _rates?.keys.toList() ?? [];

  int planCount(String version) {
    if (_rates == null) return 0;
    final tables = _rates![version] as List?;
    if (tables == null || tables.isEmpty) return 0;
    final firstRow = (tables.first as List?)?.firstOrNull;
    if (firstRow is! Map) return 0;
    final n = (firstRow['values'] as List?)?.length ?? 0;
    // 惠享版仅提供单一计划。
    if (version == '惠享版') return 1;
    return n ~/ _valuesPerPlan;
  }

  bool get hasGender => false;
  bool get hasPart => false;

  List<String> getVersions() {
    final keys = _rates?.keys.toList() ?? [];
    keys.sort((a, b) {
      final ia = _versionOrder.indexOf(a);
      final ib = _versionOrder.indexOf(b);
      // 未在预定义顺序中的版本放在最后，按字母排序。
      if (ia == -1 && ib == -1) return a.compareTo(b);
      if (ia == -1) return 1;
      if (ib == -1) return -1;
      return ia.compareTo(ib);
    });
    return keys;
  }

  RateQueryResult query(RateQueryParam param) {
    if (_rates == null) return const RateQueryResult(error: '费率数据未加载');
    final tables = _rates![param.version] as List?;
    if (tables == null || tables.isEmpty) {
      return const RateQueryResult(error: '该版本无费率数据');
    }
    try {
      switch (param.version) {
        case '惠享版': return _queryHuixiang(tables, param);
        case '悦享版': return _queryMultiPlan(tables, param, planCount: 4);
        case '尊享版': return _queryMultiPlan(tables, param, planCount: 3);
        case '尊享易核版': return _queryZunxiangYihe(tables, param);
        case '易核版': return _queryYihe(tables, param);
        case '加享版': return _queryJiaxiang(tables, param);
        case '颐享版': return _queryYixiang(tables, param);
        default: return const RateQueryResult(error: '不支持的版本');
      }
    } catch (e) {
      return RateQueryResult(error: '查询错误: $e');
    }
  }

  // --- Simple lookups (for ProposalPage) ---

  num? lookupRate(String name, int age) {
    if (_rates == null) return null;
    final versionRates = _rates![name] as List<dynamic>?;
    if (versionRates == null || versionRates.isEmpty) return null;
    final table = versionRates[0];
    if (table is! List<dynamic>) return null;
    return _findRateValue(table, age);
  }

  num? lookupRenewalRate(String name, int age) {
    if (_rates == null) return null;
    final versionRates = _rates![name] as List<dynamic>?;
    if (versionRates == null || versionRates.length < 2) return null;
    final table = versionRates[1];
    if (table is! List<dynamic>) return null;
    return _findRateValue(table, age);
  }

  num? lookupJiaxiangRate(int age, String planId) {
    if (_rates == null) return null;
    final versionRates = _rates!['加享版'] as List<dynamic>?;
    if (versionRates == null || versionRates.isEmpty) return null;
    final planIdx = int.tryParse(planId.replaceAll('plan', '')) ?? 1;
    final table = versionRates[0];
    if (table is! List<dynamic>) return null;
    for (final row in table) {
      if (row is! Map) continue;
      final ageStr = row['age']?.toString() ?? '';
      final values = row['values'];
      if (values is! List) continue;
      if (_ageInRange(ageStr, age) && values.length >= planIdx) {
        final val = values[planIdx - 1];
        if (val is num) return val;
      }
    }
    return null;
  }

  num? lookupJiaxiangRenewalRate(int age, String planId) {
    if (_rates == null) return null;
    final versionRates = _rates!['加享版'] as List<dynamic>?;
    if (versionRates == null || versionRates.length < 2) return null;
    final planIdx = int.tryParse(planId.replaceAll('plan', '')) ?? 1;
    final table = versionRates[1];
    if (table is! List<dynamic>) return null;
    for (final row in table) {
      if (row is! Map) continue;
      final ageStr = row['age']?.toString() ?? '';
      final values = row['values'];
      if (values is! List) continue;
      if (_ageInRange(ageStr, age) && values.length >= planIdx) {
        final val = values[planIdx - 1];
        if (val is num) return val;
      }
    }
    return null;
  }

  num? _findRateValue(List table, int age) {
    for (final row in table) {
      if (row is! Map) continue;
      final ageStr = row['age']?.toString() ?? '';
      final values = row['values'];
      if (values is! List) continue;
      if (_ageInRange(ageStr, age) && values.isNotEmpty) {
        final val = values[0];
        if (val is num) return val;
      }
    }
    return null;
  }

  bool _ageInRange(String ageStr, int age) {
    if (ageStr.contains('-')) {
      final parts = ageStr.split('-');
      final low = int.tryParse(parts[0]) ?? 0;
      final high = int.tryParse(parts[1]) ?? 999;
      return age >= low && age <= high;
    }
    return (int.tryParse(ageStr) ?? -1) == age;
  }

  int _colIns(String insuranceType) =>
      insuranceType.contains('无') ? _insuranceWithoutIndex : _insuranceWithIndex;

  String _planLabel(int index) =>
      index >= 0 && index < _planLabels.length ? _planLabels[index] : '${index + 1}';

  RateQueryResult _queryHuixiang(List tables, RateQueryParam p) {
    final genderGroup = p.gender == '女' ? 3 : 0;
    if (genderGroup >= tables.length) {
      return const RateQueryResult(error: '无该性别费率表');
    }
    final genderTables = tables.sublist(genderGroup, genderGroup + 3);
    final table = _findTableBySingleAge(genderTables, p.age);
    if (table == null) return const RateQueryResult(error: '未找到匹配年龄的费率表');
    final row = _findExactAge(table, p.age, exact: true);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');

    final vals = _castNumList(row['values']);
    final label = '惠享版 ${p.gender == '女' ? '女性' : '男性'} ${p.age}岁';

    if (vals.length == 2) {
      final ci = _colIns(p.insuranceType);
      if (ci >= vals.length) return const RateQueryResult(error: '该年龄仅有部分费率数据');
      return RateQueryResult(rate: vals[ci], tableLabel: label);
    }

    if (p.policyType == '首次投保') {
      final ci = _colIns(p.insuranceType);
      if (ci >= vals.length) return const RateQueryResult(error: '无该条件费率');
      return RateQueryResult(rate: vals[ci], tableLabel: label);
    }
    final ci = 2 + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '无续保费率');
    return RateQueryResult(rate: vals[ci], tableLabel: label);
  }

  RateQueryResult _queryMultiPlan(List tables, RateQueryParam p, {required int planCount}) {
    final ti = p.policyType == '续保' && tables.length > 1 ? 1 : 0;
    if (ti >= tables.length) return const RateQueryResult(error: '无该投保类型费率表');
    final table = tables[ti];
    if (table is! List) return const RateQueryResult(error: '费率表格式错误');
    final row = _findAgeRow(table, p.age);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = _castNumList(row['values']);
    if (p.planIndex >= planCount) return const RateQueryResult(error: '无该计划费率');
    final ci = p.planIndex * _valuesPerPlan + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '${p.version} ${p.policyType} 计划${_planLabel(p.planIndex)} ${p.age}岁',
    );
  }

  RateQueryResult _queryZunxiangYihe(List tables, RateQueryParam p) {
    final isBasic = p.partType != '可选部分';
    final isNew = p.policyType == '首次投保';
    final isOld = p.age >= 66;

    int ti;
    if (isBasic) {
      if (isNew) {
        ti = isOld ? 1 : 0;
      } else {
        ti = 2;
      }
    } else {
      return const RateQueryResult(error: '尊享易核版可选部分费率查询暂不支持');
    }

    if (ti >= tables.length) return const RateQueryResult(error: '无匹配费率表');
    final table = tables[ti];
    if (table is! List) return const RateQueryResult(error: '费率表格式错误');
    final row = _findAgeRow(table, p.age);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = _castNumList(row['values']);
    if (p.planIndex >= 3) return const RateQueryResult(error: '仅支持计划一至三');
    final ci = p.planIndex * _valuesPerPlan + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '尊享易核版 ${isBasic ? '基本部分' : '可选部分'} ${p.policyType} 计划${_planLabel(p.planIndex)} ${p.age}岁',
    );
  }

  RateQueryResult _queryYihe(List tables, RateQueryParam p) {
    final isBasic = p.partType != '可选部分';
    final isNew = p.policyType == '首次投保';
    int ti;
    if (isBasic) {
      ti = isNew ? 0 : 1;
    } else {
      ti = isNew ? 2 : 3;
    }
    if (ti >= tables.length) return const RateQueryResult(error: '无匹配费率表');
    final table = tables[ti];
    if (table is! List) return const RateQueryResult(error: '费率表格式错误');
    final row = _findAgeRow(table, p.age);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = _castNumList(row['values']);
    if (p.planIndex >= 3) return const RateQueryResult(error: '仅支持计划一至三');
    final ci = p.planIndex * _valuesPerPlan + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '易核版 ${isBasic ? '基本部分' : '可选部分'} ${p.policyType} 计划${_planLabel(p.planIndex)} ${p.age}岁',
    );
  }

  RateQueryResult _queryJiaxiang(List tables, RateQueryParam p) {
    if (p.planIndex <= 1) {
      final ti = p.policyType == '续保' ? 1 : 0;
      if (ti >= tables.length) return const RateQueryResult(error: '无匹配费率表');
      final table = tables[ti];
      if (table is! List) return const RateQueryResult(error: '费率表格式错误');
      final row = _findAgeRow(table, p.age);
      if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
      final vals = _castNumList(row['values']);
      final ci = p.planIndex * _valuesPerPlan + _colIns(p.insuranceType);
      if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
      return RateQueryResult(
        rate: vals[ci],
        tableLabel: '加享版 计划${_planLabel(p.planIndex)} ${p.policyType} ${p.age}岁',
      );
    }

    final isNew = p.policyType == '首次投保';
    final isBasic = p.partType != '可选部分';
    final plan3_5Idx = p.planIndex - 2;

    int baseTi;
    if (isBasic) {
      baseTi = isNew ? 2 : 4;
    } else {
      baseTi = isNew ? 6 : 8;
    }
    if (baseTi + 6 > tables.length) return const RateQueryResult(error: '无匹配费率表');

    final table = _findTableBySingleAge(tables.sublist(baseTi, baseTi + 6), p.age);
    if (table == null) return const RateQueryResult(error: '该年龄无匹配费率表');

    final row = _findExactAge(table, p.age, exact: false);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = _castNumList(row['values']);
    final ci = plan3_5Idx * _valuesPerPlan + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    final partLabel = isBasic ? '基本部分' : '可选部分';
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '加享版 计划${_planLabel(p.planIndex)} $partLabel ${p.policyType} ${p.age}岁',
    );
  }

  RateQueryResult _queryYixiang(List tables, RateQueryParam p) {
    final isBasic = p.partType != '可选部分';

    int baseTi;
    if (isBasic) {
      baseTi = 0;
    } else {
      baseTi = 8;
    }
    if (baseTi + 8 > tables.length) return const RateQueryResult(error: '无匹配费率表');
    final table = _findTableBySingleAge(tables.sublist(baseTi, baseTi + 8), p.age);
    if (table == null) return const RateQueryResult(error: '该年龄无匹配费率表');

    final row = _findExactAge(table, p.age, exact: false);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = _castNumList(row['values']);
    final ci = p.planIndex * _valuesPerPlan + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    final plans = ['中国(含港澳台)', '全球除美国', '全球'];
    final planLabel = p.planIndex >= 0 && p.planIndex < plans.length
        ? plans[p.planIndex]
        : '计划${p.planIndex}';
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '颐享版 ${isBasic ? '基本部分' : '可选部分'} 昂贵0%·0免赔 $planLabel ${p.age}岁',
    );
  }

  List? _findTableBySingleAge(List tables, int age) {
    for (final t in tables) {
      if (t is! List) continue;
      if (t.isEmpty) continue;
      final firstAge = t.first['age']?.toString() ?? '';
      final lastAge = t.last['age']?.toString() ?? '';
      final a1 = _parseAge(firstAge);
      final a2 = _parseAge(lastAge);
      if (a1 == null || a2 == null) continue;
      if (age >= a1 && age <= a2) return t;
    }
    return null;
  }

  Map? _findExactAge(List rows, int age, {bool exact = false}) {
    // 先尝试精确匹配（如惠享版中存在 '30' 这种单一年龄行）。
    for (final r in rows) {
      if (r is! Map) continue;
      final a = r['age']?.toString() ?? '';
      if (a == age.toString()) return r;
    }
    // 精确未命中时，按年龄段匹配；不再静默兜底 rows.last。
    for (final r in rows) {
      if (r is! Map) continue;
      final a = r['age']?.toString() ?? '';
      if (_ageMatch(a, age)) return r;
    }
    return null;
  }

  Map? _findAgeRow(List rows, int age) {
    for (final r in rows) {
      if (r is! Map) continue;
      final a = r['age']?.toString() ?? '';
      if (_ageMatch(a, age)) return r;
    }
    return null;
  }

  bool _ageMatch(String ageStr, int age) {
    final parts = ageStr.replaceAll('岁', '').split('-').map((s) => s.trim()).toList();
    final a1 = int.tryParse(parts[0]);
    final a2 = parts.length > 1 ? int.tryParse(parts[1]) : a1;
    if (a1 == null) return false;
    return age >= a1 && age <= (a2 ?? a1);
  }

  int? _parseAge(String ageStr) {
    final s = ageStr.replaceAll('岁', '').split('-')[0].trim();
    return int.tryParse(s);
  }

  List<num> _castNumList(dynamic values) {
    if (values is! List) return [];
    return values.whereType<num>().toList();
  }
}
