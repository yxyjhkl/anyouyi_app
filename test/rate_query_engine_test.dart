import 'package:flutter_test/flutter_test.dart';
import 'package:anyouyi_app/data/rate_query_engine.dart';

Map<String, dynamic> _mockRates() => {
  '惠享版': [
    // Table 0: male 0-35, first-time [insured, uninsured, renewal_insured, renewal_uninsured]
    [
      {'age': '0-5', 'values': [100, 200, 110, 210]},
      {'age': '6-10', 'values': [120, 220, 130, 230]},
      {'age': '30', 'values': [500, 1000, 550, 1050]},
    ],
    // Table 1: male 36-80
    [
      {'age': '36-40', 'values': [600, 1200]},
      {'age': '41-45', 'values': [800, 1500]},
    ],
    // Table 2: male 81-100
    [
      {'age': '81-85', 'values': [2000, 4000]},
    ],
    // Table 3: female 0-34
    [
      {'age': '0-5', 'values': [90, 180, 99, 189]},
      {'age': '30', 'values': [480, 960, 528, 1008]},
    ],
    // Table 4: female 35-79
    [
      {'age': '35-40', 'values': [550, 1100]},
    ],
    // Table 5: female 80-100
    [
      {'age': '80-85', 'values': [1800, 3600]},
    ],
  ],
  '悦享版': [
    // Table 0: first-time, 14 rows, 8 values (4 plans × 2 ins types)
    [
      {'age': '0-5', 'values': [585, 1242, 730, 1549, 940, 1995, 1248, 2598]},
      {'age': '30', 'values': [800, 1600, 1000, 2000, 1200, 2400, 1400, 2800]},
    ],
    // Table 1: renewal
    [
      {'age': '0-5', 'values': [636, 1350, 793, 1684, 1022, 2168, 1356, 2824]},
      {'age': '30', 'values': [870, 1740, 1087, 2174, 1305, 2610, 1522, 3044]},
    ],
  ],
  '尊享版': [
    // first-time, 3 plans × 2 ins types = 6 values
    [
      {'age': '0-5', 'values': [1633, 3247, 2000, 3505, 3931, 5536]},
      {'age': '30', 'values': [2000, 4000, 2500, 4500, 5000, 7000]},
    ],
    // renewal
    [
      {'age': '0-5', 'values': [1775, 3529, 2174, 3810, 4273, 6017]},
      {'age': '30', 'values': [2200, 4400, 2700, 4700, 5200, 7200]},
    ],
  ],
  '尊享易核版': [
    // Table 0: basic first-time 0-65
    [
      {'age': '0-5', 'values': [2152, 3605, 1843, 3087, 1112, 1863]},
      {'age': '30', 'values': [2200, 3650, 1900, 3150, 1150, 1900]},
    ],
    // Table 1: basic first-time 66+
    [
      {'age': '66-70', 'values': [11655, 19883, 8331, 14211, 5757, 9821]},
    ],
    // Table 2: renewal (all ages)
    [
      {'age': '0-5', 'values': [8, 13, 9, 15, 35, 35]},
      {'age': '30', 'values': [9, 14, 10, 16, 36, 36]},
    ],
  ],
  '易核版': [
    // Table 0: basic first-time
    [
      {'age': '0-5', 'values': [1046, 2481, 748, 1775, 481, 1144]},
      {'age': '30', 'values': [1300, 2800, 900, 2000, 600, 1300]},
    ],
    // Table 1: basic renewal
    [
      {'age': '30', 'values': [1413, 3044, 978, 2174, 652, 1413]},
    ],
    // Table 2: optional first-time
    [
      {'age': '30', 'values': [100, 200, 80, 150, 50, 100]},
    ],
    // Table 3: optional renewal
    [
      {'age': '30', 'values': [110, 220, 88, 165, 55, 110]},
    ],
  ],
  '加享版': [
    // Table 0: plan1 first-time
    [
      {'age': '0-5', 'values': [89, 92, 1401, 2014]},
      {'age': '30', 'values': [200, 300, 2500, 3500]},
    ],
    // Table 1: plan1 renewal
    [
      {'age': '0-5', 'values': [97, 100, 1517, 2184]},
      {'age': '30', 'values': [220, 330, 2700, 3800]},
    ],
    // Table 2: plan3-5 basic first-time 0-36
    [
      {'age': '0-5', 'values': [2781, 3303, 4862, 3039, 3633, 5348]},
      {'age': '30', 'values': [3000, 3500, 5000, 3200, 3800, 5500]},
    ],
    // Table 3: plan3-5 basic first-time 37-60
    [
      {'age': '37-40', 'values': [3394, 4012, 5870, 3711, 4413, 6457]},
    ],
    // Table 4: basic renewal 0-36
    [
      {'age': '30', 'values': [3300, 3850, 5500, 3520, 4180, 6050]},
    ],
    // Table 5: basic renewal 37-60
    [
      {'age': '37-40', 'values': [3733, 4413, 6457, 4082, 4854, 7103]},
    ],
    // Table 6: optional first-time 0-34
    [
      {'age': '30', 'values': [3600, 4200, 6200, 3900, 4600, 6800]},
    ],
    // Table 7: optional first-time 35-79
    [
      {'age': '35-40', 'values': [3630, 4283, 6246, 3969, 4712, 6870]},
    ],
    // Table 8: optional renewal 0-34 (not used in test)
    [
      {'age': '30', 'values': [3960, 4620, 6820, 4290, 5060, 7480]},
    ],
    // Table 9: optional renewal 35-79 (not used in test)
    [
      {'age': '35-40', 'values': [3993, 4711, 6871, 4366, 5183, 7557]},
    ],
    // Table 10: plan3 basic first-time 80-100
    [
      {'age': '80-85', 'values': [8000, 9000, 12000]},
    ],
    // Table 11: plan3 basic renewal 80-100
    [
      {'age': '80-85', 'values': [8800, 9900, 13200]},
    ],
  ],
  '颐享版': [
    // Basic part (tables 0-7): plan0 first (young/old), plan0 first-old (young/old),
    //   plan0 renewal (young/old), plan0 renewal-old (young/old)
    // Table 0: basic first 0-33
    [
      {'age': '0-5', 'values': [8481, 9751, 13989, 8649, 10044, 14409]},
      {'age': '30', 'values': [8400, 9700, 13900, 8600, 10000, 14400]},
    ],
    // Table 1: basic first 34-70
    [
      {'age': '34-40', 'values': [8473, 9743, 13981, 8641, 10035, 14400]},
    ],
    // Table 2: basic first-old 0-34
    [
      {'age': '30', 'values': [5000, 6000, 7000, 5200, 6200, 7200]},
    ],
    // Table 3: basic first-old 35-70
    [
      {'age': '35-40', 'values': [3996, 4738, 6591, 4075, 4881, 6789]},
    ],
    // Tables 4-7: basic renewal (not queried by first-time policyType)
    [
      {'age': '30', 'values': [10602, 12195, 17066, 10816, 12560, 17346]},
    ],
    [
      {'age': '37-40', 'values': [11113, 12781, 17896, 11336, 13164, 18189]},
    ],
    [
      {'age': '30', 'values': [4807, 5119, 6953, 4905, 5273, 7124]},
    ],
    [
      {'age': '37-40', 'values': [5140, 6090, 8272, 5242, 6273, 8475]},
    ],
    // Optional part (tables 8-15): plan0 first (young/old), first-old, renewal, renewal-old
    [
      {'age': '30', 'values': [11524, 13255, 18550, 11757, 13653, 18855]},
    ],
    [
      {'age': '34-40', 'values': [11890, 13675, 19149, 12129, 14086, 19463]},
    ],
    [
      {'age': '30', 'values': [5225, 5564, 7557, 5331, 5731, 7743]},
    ],
    [
      {'age': '35-40', 'values': [5431, 6436, 8740, 5537, 6630, 8955]},
    ],
    [
      {'age': '30', 'values': [11508, 13315, 19218, 11737, 13715, 19795]},
    ],
    [
      {'age': '37-40', 'values': [14606, 16898, 24391, 14897, 17405, 25123]},
    ],
    [
      {'age': '30', 'values': [8335, 10466, 15102, 8500, 10656, 15365]},
    ],
    [
      {'age': '37-40', 'values': [9304, 10992, 16857, 9493, 11045, 17150]},
    ],
  ],
};

void main() {
  late RateQueryEngine engine;

  setUp(() {
    engine = RateQueryEngine();
  });

  group('基础状态', () {
    test('初始未加载', () {
      expect(engine.loaded, false);
      expect(engine.versions, []);
      expect(engine.getVersions(), []);
      expect(engine.planCount('惠享版'), 0);
    });

    test('loadFromData 后 loaded 为 true', () {
      engine.loadFromData(_mockRates());
      expect(engine.loaded, true);
      expect(engine.versions.isNotEmpty, true);
    });
  });

  group('getVersions 排序', () {
    test('按预定义顺序返回', () {
      engine.loadFromData({'尊享版': [], '惠享版': []});
      expect(engine.getVersions(), ['惠享版', '尊享版']);
    });
  });

  group('planCount', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('惠享版返回 1', () {
      expect(engine.planCount('惠享版'), 1);
    });

    test('悦享版返回 4', () {
      expect(engine.planCount('悦享版'), 4);
    });

    test('未知版本返回 0', () {
      expect(engine.planCount('不存在版本'), 0);
    });
  });

  group('query - 惠享版', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('男性30岁首次有医保', () {
      final r = engine.query(const RateQueryParam(version: '惠享版', age: 30, gender: '男'));
      expect(r.error, isNull);
      expect(r.rate, 500);
      expect(r.tableLabel, contains('惠享版'));
    });

    test('女性30岁首次有医保', () {
      final r = engine.query(const RateQueryParam(version: '惠享版', age: 30, gender: '女'));
      expect(r.error, isNull);
      expect(r.rate, 480);
    });

    test('男性30岁续保有医保', () {
      final r = engine.query(const RateQueryParam(version: '惠享版', age: 30, gender: '男', policyType: '续保'));
      expect(r.error, isNull);
      expect(r.rate, 550);
    });

    test('男性30岁首次无医保', () {
      final r = engine.query(const RateQueryParam(version: '惠享版', age: 30, gender: '男', insuranceType: '无基本医疗保险'));
      expect(r.error, isNull);
      expect(r.rate, 1000);
    });

    test('男性41岁首次有医保（跨表匹配）', () {
      final r = engine.query(const RateQueryParam(version: '惠享版', age: 41, gender: '男'));
      expect(r.error, isNull);
      expect(r.rate, 800);
    });
  });

  group('query - 悦享版', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('30岁首次计划一有医保', () {
      final r = engine.query(const RateQueryParam(version: '悦享版', age: 30, planIndex: 0));
      expect(r.error, isNull);
      expect(r.rate, 800);
      expect(r.tableLabel, contains('计划一'));
    });

    test('30岁首次计划二无医保', () {
      final r = engine.query(const RateQueryParam(version: '悦享版', age: 30, planIndex: 1, insuranceType: '无基本医疗保险'));
      expect(r.error, isNull);
      expect(r.rate, 2000);
    });

    test('30岁续保计划一', () {
      final r = engine.query(const RateQueryParam(version: '悦享版', age: 30, planIndex: 0, policyType: '续保'));
      expect(r.error, isNull);
      expect(r.rate, 870);
    });

    test('超出计划范围返回错误', () {
      final r = engine.query(const RateQueryParam(version: '悦享版', age: 30, planIndex: 10));
      expect(r.error, isNotNull);
    });
  });

  group('query - 尊享版', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('30岁首次计划二有医保', () {
      final r = engine.query(const RateQueryParam(version: '尊享版', age: 30, planIndex: 1));
      expect(r.error, isNull);
      expect(r.rate, 2500);
    });

    test('30岁续保计划三有医保', () {
      final r = engine.query(const RateQueryParam(version: '尊享版', age: 30, planIndex: 2, policyType: '续保'));
      expect(r.error, isNull);
      expect(r.rate, 5200);
    });
  });

  group('query - 尊享易核版', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('基本部分 30岁首次有医保', () {
      final r = engine.query(const RateQueryParam(version: '尊享易核版', age: 30));
      expect(r.error, isNull);
      expect(r.rate, 2200);
    });

    test('基本部分 66岁首次有医保', () {
      final r = engine.query(const RateQueryParam(version: '尊享易核版', age: 66));
      expect(r.error, isNull);
      expect(r.rate, 11655);
    });

    test('基本部分 30岁续保有医保', () {
      final r = engine.query(const RateQueryParam(version: '尊享易核版', age: 30, policyType: '续保'));
      expect(r.error, isNull);
      expect(r.rate, 9);
    });

    test('可选部分返回错误', () {
      final r = engine.query(const RateQueryParam(version: '尊享易核版', age: 30, partType: '可选部分'));
      expect(r.error, contains('暂不支持'));
    });
  });

  group('query - 易核版', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('基本部分 30岁首次计划一有医保', () {
      final r = engine.query(const RateQueryParam(version: '易核版', age: 30, planIndex: 0));
      expect(r.error, isNull);
      expect(r.rate, 1300);
    });

    test('基本部分 30岁续保计划一有医保', () {
      final r = engine.query(const RateQueryParam(version: '易核版', age: 30, planIndex: 0, policyType: '续保'));
      expect(r.error, isNull);
      expect(r.rate, 1413);
    });

    test('可选部分 30岁首次计划一有医保', () {
      final r = engine.query(const RateQueryParam(version: '易核版', age: 30, partType: '可选部分'));
      expect(r.error, isNull);
      expect(r.rate, 100);
    });

    test('可选部分 30岁续保计划一有医保', () {
      final r = engine.query(const RateQueryParam(version: '易核版', age: 30, partType: '可选部分', policyType: '续保'));
      expect(r.error, isNull);
      expect(r.rate, 110);
    });
  });

  group('query - 加享版', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('计划一 30岁首次有医保', () {
      final r = engine.query(const RateQueryParam(version: '加享版', age: 30, planIndex: 0));
      expect(r.error, isNull);
      expect(r.rate, 200);
    });

    test('计划一 30岁续保有医保', () {
      final r = engine.query(const RateQueryParam(version: '加享版', age: 30, planIndex: 0, policyType: '续保'));
      expect(r.error, isNull);
      expect(r.rate, 220);
    });

    test('计划三 30岁首次基本部分有医保', () {
      final r = engine.query(const RateQueryParam(version: '加享版', age: 30, planIndex: 2));
      expect(r.error, isNull);
      expect(r.rate, 3000);
    });

    test('计划三 30岁首次可选部分有医保', () {
      final r = engine.query(const RateQueryParam(version: '加享版', age: 30, planIndex: 2, partType: '可选部分'));
      expect(r.error, isNull);
      expect(r.rate, 3600);
    });
  });

  group('query - 颐享版', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('基本部分 30岁首次有医保 计划0', () {
      final r = engine.query(const RateQueryParam(version: '颐享版', age: 30, planIndex: 0));
      expect(r.error, isNull);
      expect(r.rate, 8400);
    });

    test('可选部分 30岁首次有医保 计划0', () {
      final r = engine.query(const RateQueryParam(version: '颐享版', age: 30, planIndex: 0, partType: '可选部分'));
      expect(r.error, isNull);
      expect(r.rate, 11524);
    });
  });

  group('query - 错误处理', () {
    test('未加载数据返回错误', () {
      final r = engine.query(const RateQueryParam(version: '惠享版', age: 30));
      expect(r.error, contains('未加载'));
    });

    test('不支持的版本', () {
      engine.loadFromData(_mockRates());
      final r = engine.query(const RateQueryParam(version: '不存在版本', age: 30));
      expect(r.error, contains('版本'));
    });

    test('年龄无匹配', () {
      engine.loadFromData({'惠享版': [
        [{'age': '0-5', 'values': [100, 200]}],
        [], [], [], [], [],
      ]});
      final r = engine.query(const RateQueryParam(version: '惠享版', age: 30, gender: '男'));
      expect(r.rate, isNull);
      expect(r.error, isNotNull);
    });

    test('年龄区间未命中返回错误而非兜底', () {
      engine.loadFromData({'悦享版': [
        [
          {'age': '0-5', 'values': [100, 200, 300, 400, 500, 600, 700, 800]},
          {'age': '31-35', 'values': [110, 210, 310, 410, 510, 610, 710, 810]},
        ],
      ]});
      // 30 岁不在任何区间（0-5 与 31-35 之间），应返回错误而不是 rows.last。
      final r = engine.query(const RateQueryParam(version: '悦享版', age: 30));
      expect(r.rate, isNull);
      expect(r.error, contains('年龄'));
    });
  });

  group('简单查询方法', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('lookupRate', () {
      final r = engine.lookupRate('惠享版', 30);
      expect(r, 500);
    });

    test('lookupRate 空数据返回 null', () {
      engine.loadFromData({'惠享版': []});
      expect(engine.lookupRate('惠享版', 30), isNull);
    });

    test('lookupRenewalRate', () {
      // 惠享版 table[1] = male 36-80, age 42 matches row age=41-45
      final r = engine.lookupRenewalRate('惠享版', 42);
      expect(r, 800);
    });

    test('lookupRenewalRate 不足2表返回 null', () {
      engine.loadFromData({'未知版': [[{'age': '30', 'values': [100]}]]});
      expect(engine.lookupRenewalRate('未知版', 30), isNull);
    });

    test('lookupJiaxiangRate', () {
      final r = engine.lookupJiaxiangRate(30, 'plan1');
      expect(r, 200);
    });

    test('lookupJiaxiangRenewalRate', () {
      final r = engine.lookupJiaxiangRenewalRate(30, 'plan1');
      expect(r, 220);
    });
  });

  group('年龄匹配', () {
    setUp(() => engine.loadFromData(_mockRates()));

    test('lookupRate 年龄区间匹配', () {
      expect(engine.lookupRate('惠享版', 3), 100);
      expect(engine.lookupRate('惠享版', 7), 120);
      expect(engine.lookupRate('惠享版', 35), isNull);
    });

    test('lookupJiaxiangRate 提取 plan index', () {
      final r = engine.lookupJiaxiangRate(30, 'plan2');
      expect(r, 300);
    });
  });
}
