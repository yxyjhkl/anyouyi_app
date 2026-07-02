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
  Map<String, dynamic>? _rates;

  bool get loaded => _rates != null;

  Future<void> load() async {
    final str = await rootBundle.loadString('assets/data/rates/rates.json');
    _rates = json.decode(str) as Map<String, dynamic>;
  }

  void loadFromData(Map<String, dynamic> rates) {
    _rates = rates;
  }

  List<String> get versions => _rates?.keys.toList() ?? [];

  int planCount(String version) {
    if (_rates == null) return 0;
    final tables = _rates![version] as List?;
    if (tables == null || tables.isEmpty) return 0;
    final firstRow = (tables.first as List?)?.firstOrNull as Map?;
    if (firstRow == null) return 0;
    final n = (firstRow['values'] as List?)?.length ?? 0;
    if (version == '惠享版') return 1;
    return n ~/ 2;
  }

  bool get hasGender => false;
  bool get hasPart => false;

  List<String> getVersions() {
    final keys = _rates?.keys.toList() ?? [];
    keys.sort((a, b) {
      const order = ['惠享版', '悦享版', '尊享版', '尊享易核版', '易核版', '加享版', '颐享版'];
      return order.indexOf(a).compareTo(order.indexOf(b));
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
        case '悦享版': return _queryMultiPlan(tables, param, 4);
        case '尊享版': return _queryMultiPlan(tables, param, 3);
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
    final table = versionRates[0] as List<dynamic>;
    return _findRateValue(table, age);
  }

  num? lookupRenewalRate(String name, int age) {
    if (_rates == null) return null;
    final versionRates = _rates![name] as List<dynamic>?;
    if (versionRates == null || versionRates.length < 2) return null;
    final table = versionRates[1] as List<dynamic>;
    return _findRateValue(table, age);
  }

  num? lookupJiaxiangRate(int age, String planId) {
    if (_rates == null) return null;
    final versionRates = _rates!['加享版'] as List<dynamic>?;
    if (versionRates == null || versionRates.isEmpty) return null;
    final planIdx = int.tryParse(planId.replaceAll('plan', '')) ?? 1;
    final table = versionRates[0] as List<dynamic>;
    for (final row in table) {
      final m = row as Map;
      final ageStr = m['age'] as String;
      final values = m['values'] as List<dynamic>;
      if (_ageInRange(ageStr, age) && values.length >= planIdx) return (values[planIdx - 1] as num);
    }
    return null;
  }

  num? lookupJiaxiangRenewalRate(int age, String planId) {
    if (_rates == null) return null;
    final versionRates = _rates!['加享版'] as List<dynamic>?;
    if (versionRates == null || versionRates.length < 2) return null;
    final planIdx = int.tryParse(planId.replaceAll('plan', '')) ?? 1;
    final table = versionRates[1] as List<dynamic>;
    for (final row in table) {
      final m = row as Map;
      final ageStr = m['age'] as String;
      final values = m['values'] as List<dynamic>;
      if (_ageInRange(ageStr, age) && values.length >= planIdx) return (values[planIdx - 1] as num);
    }
    return null;
  }

  num? _findRateValue(List table, int age) {
    for (final row in table) {
      final m = row as Map;
      final ageStr = m['age'] as String;
      final values = m['values'] as List<dynamic>;
      if (_ageInRange(ageStr, age) && values.isNotEmpty) return (values[0] as num);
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

  int _colIns(String insuranceType) => insuranceType.contains('无') ? 1 : 0;

  RateQueryResult _queryHuixiang(List tables, RateQueryParam p) {
    final genderGroup = p.gender == '女' ? 3 : 0;
    final genderTables = tables.sublist(genderGroup, genderGroup + 3);
    final table = _findTableBySingleAge(genderTables, p.age);
    if (table == null) return const RateQueryResult(error: '未找到匹配年龄的费率表');
    final row = _findExactAge(table, p.age, exact: true);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');

    final vals = (row['values'] as List).cast<num>();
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

  RateQueryResult _queryMultiPlan(List tables, RateQueryParam p, int nPlans) {
    final ti = p.policyType == '续保' && tables.length > 1 ? 1 : 0;
    if (ti >= tables.length) return const RateQueryResult(error: '无该投保类型费率表');
    final table = tables[ti] as List;
    final row = _findAgeRow(table, p.age);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = (row['values'] as List).cast<num>();
    if (p.planIndex >= nPlans) return const RateQueryResult(error: '无该计划费率');
    final ci = p.planIndex * 2 + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '${p.version} ${p.policyType} 计划${['一','二','三','四','五'][p.planIndex]} ${p.age}岁',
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
    final table = tables[ti] as List;
    final row = _findAgeRow(table, p.age);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = (row['values'] as List).cast<num>();
    if (p.planIndex >= 3) return const RateQueryResult(error: '仅支持计划一至三');
    final ci = p.planIndex * 2 + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '尊享易核版 ${isBasic ? '基本部分' : '可选部分'} ${p.policyType} 计划${['一','二','三'][p.planIndex]} ${p.age}岁',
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
    final table = tables[ti] as List;
    final row = _findAgeRow(table, p.age);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = (row['values'] as List).cast<num>();
    if (p.planIndex >= 3) return const RateQueryResult(error: '仅支持计划一至三');
    final ci = p.planIndex * 2 + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '易核版 ${isBasic ? '基本部分' : '可选部分'} ${p.policyType} 计划${['一','二','三'][p.planIndex]} ${p.age}岁',
    );
  }

  RateQueryResult _queryJiaxiang(List tables, RateQueryParam p) {
    if (p.planIndex <= 1) {
      final ti = p.policyType == '续保' ? 1 : 0;
      if (ti >= tables.length) return const RateQueryResult(error: '无匹配费率表');
      final table = tables[ti] as List;
      final row = _findAgeRow(table, p.age);
      if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
      final vals = (row['values'] as List).cast<num>();
      final ci = p.planIndex * 2 + _colIns(p.insuranceType);
      if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
      return RateQueryResult(
        rate: vals[ci],
        tableLabel: '加享版 计划${['一','二'][p.planIndex]} ${p.policyType} ${p.age}岁',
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

    final table = _findTableBySingleAge(tables.sublist(baseTi, baseTi + 6), p.age);
    if (table == null) return const RateQueryResult(error: '该年龄无匹配费率表');

    final row = _findExactAge(table, p.age, exact: false);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = (row['values'] as List).cast<num>();
    final ci = plan3_5Idx * 2 + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    final partLabel = isBasic ? '基本部分' : '可选部分';
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '加享版 计划${['三','四','五'][plan3_5Idx]} $partLabel ${p.policyType} ${p.age}岁',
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
    final table = _findTableBySingleAge(tables.sublist(baseTi, baseTi + 8), p.age);
    if (table == null) return const RateQueryResult(error: '该年龄无匹配费率表');

    final row = _findExactAge(table, p.age, exact: false);
    if (row == null) return const RateQueryResult(error: '该年龄无费率数据');
    final vals = (row['values'] as List).cast<num>();
    final ci = p.planIndex * 2 + _colIns(p.insuranceType);
    if (ci >= vals.length) return const RateQueryResult(error: '数据列不完整');
    final plans = ['中国(含港澳台)', '全球除美国', '全球'];
    return RateQueryResult(
      rate: vals[ci],
      tableLabel: '颐享版 ${isBasic ? '基本部分' : '可选部分'} 昂贵0%·0免赔 ${plans[p.planIndex]} ${p.age}岁',
    );
  }

  List? _findTableBySingleAge(List tables, int age) {
    for (final t in tables) {
      final rows = (t as List);
      if (rows.isEmpty) continue;
      final firstAge = rows.first['age'] as String;
      final lastAge = rows.last['age'] as String;
      final a1 = _parseAge(firstAge);
      final a2 = _parseAge(lastAge);
      if (a1 == null || a2 == null) continue;
      if (age >= a1 && age <= a2) return rows;
    }
    return null;
  }

  Map? _findExactAge(List rows, int age, {bool exact = false}) {
    for (final r in rows) {
      final a = r['age'] as String;
      if (exact) {
        if (a == age.toString()) return r as Map;
      } else if (_ageMatch(a, age)) {
        return r as Map;
      }
    }
    return rows.isNotEmpty ? rows.last as Map : null;
  }

  Map? _findAgeRow(List rows, int age) {
    for (final r in rows) {
      final a = r['age'] as String;
      if (_ageMatch(a, age)) return r as Map;
    }
    if (rows.isNotEmpty) return rows.last as Map;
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
}
