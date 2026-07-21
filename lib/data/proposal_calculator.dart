import 'rate_query_engine.dart';

class ProposalCalculation {
  final num? baseTotal;
  final num? baseRenewalTotal;
  final num? baseAfter;
  final num? baseRenewalAfter;
  final List<num?> rates;
  final List<num?> renewalRates;
  final num? rawTotal;
  final num? rawRenewalTotal;
  final num? rateAfter;
  final num? renewalAfter;
  final double factor;

  const ProposalCalculation({
    this.baseTotal,
    this.baseRenewalTotal,
    this.baseAfter,
    this.baseRenewalAfter,
    required this.rates,
    required this.renewalRates,
    this.rawTotal,
    this.rawRenewalTotal,
    this.rateAfter,
    this.renewalAfter,
    required this.factor,
  });
}

class ProposalCalculator {
  static double familyFactor(int count) {
    switch (count) {
      case 2: return 0.95;
      case 3: return 0.9;
      case 4: return 0.85;
      default: return 1.0;
    }
  }

  static ProposalCalculation calculate({
    required RateQueryEngine engine,
    required String versionName,
    required bool isJx,
    String? planId,
    required List<int> memberAges,
    required int familyCount,
  }) {
    assert(!isJx || planId != null, 'isJx 为 true 时 planId 不能为空');

    final factor = familyFactor(familyCount);

    num? baseTotal;
    num? baseRenewalTotal;
    num? baseAfter;
    num? baseRenewalAfter;

    if (isJx) {
      final baseRates = memberAges.map((a) => engine.lookupRate(versionName, a)).toList();
      final baseRenewals = memberAges.map((a) => engine.lookupRenewalRate(versionName, a)).toList();
      if (baseRates.every((r) => r != null)) baseTotal = baseRates.fold<num>(0, (s, r) => s + (r ?? 0));
      if (baseRenewals.every((r) => r != null)) baseRenewalTotal = baseRenewals.fold<num>(0, (s, r) => s + (r ?? 0));
      baseAfter = baseTotal != null ? (baseTotal * factor).round() : null;
      baseRenewalAfter = baseRenewalTotal != null ? (baseRenewalTotal * factor).round() : null;
    }

    final rates = memberAges.map((age) {
      if (isJx) {
        return engine.lookupJiaxiangRate(age, planId!);
      }
      return planId != null
          ? engine.lookupJiaxiangRate(age, planId)
          : engine.lookupRate(versionName, age);
    }).toList();
    final renewalRates = memberAges.map((age) {
      if (isJx) {
        return engine.lookupJiaxiangRenewalRate(age, planId!);
      }
      return planId != null
          ? engine.lookupJiaxiangRenewalRate(age, planId)
          : engine.lookupRenewalRate(versionName, age);
    }).toList();
    final rawTotal = rates.any((r) => r == null) ? null : rates.fold<num>(0, (s, r) => s + (r ?? 0));
    final rawRenewalTotal = renewalRates.any((r) => r == null) ? null : renewalRates.fold<num>(0, (s, r) => s + (r ?? 0));
    final rateAfter = rawTotal != null ? (rawTotal * factor).round() : null;
    final renewalAfter = rawRenewalTotal != null ? (rawRenewalTotal * factor).round() : null;

    return ProposalCalculation(
      baseTotal: baseTotal,
      baseRenewalTotal: baseRenewalTotal,
      baseAfter: baseAfter,
      baseRenewalAfter: baseRenewalAfter,
      rates: rates,
      renewalRates: renewalRates,
      rawTotal: rawTotal,
      rawRenewalTotal: rawRenewalTotal,
      rateAfter: rateAfter,
      renewalAfter: renewalAfter,
      factor: factor,
    );
  }
}
