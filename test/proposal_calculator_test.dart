import 'package:flutter_test/flutter_test.dart';
import 'package:anyouyi_app/data/proposal_calculator.dart';
import 'package:anyouyi_app/data/rate_query_engine.dart';

void main() {
  // Smoke test: ProposalCalculator compiles and works
  test('ProposalCalculator calculates correctly', () {
    final engine = RateQueryEngine();
    engine.loadFromData({
      '惠享版': [
        [
          {'age': '0-5', 'values': [100, 200, 110, 210]},
          {'age': '30', 'values': [500, 1000, 550, 1050]},
        ],
        [
          {'age': '36-40', 'values': [600, 1200]},
        ],
        [],
        [],
        [],
        [],
      ],
    });

    final calc = ProposalCalculator.calculate(
      engine: engine,
      versionName: '惠享版',
      isJx: false,
      planId: null,
      memberAges: [30],
      familyCount: 1,
    );

    expect(calc.rateAfter, 500);
    expect(calc.renewalAfter, isNull); // table[1] starts at 36, renewal for age 30 not in that table
    expect(calc.factor, 1.0);
    expect(calc.rates.length, 1);
    expect(calc.rates[0], 500);
  });

  test('ProposalCalculator family factor', () {
    expect(ProposalCalculator.familyFactor(1), 1.0);
    expect(ProposalCalculator.familyFactor(2), 0.95);
    expect(ProposalCalculator.familyFactor(3), 0.9);
    expect(ProposalCalculator.familyFactor(4), 0.85);
    expect(ProposalCalculator.familyFactor(5), 1.0);
  });
}
