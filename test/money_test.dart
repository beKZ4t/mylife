import 'package:flutter_test/flutter_test.dart';
import 'package:mylife/core/money/money.dart';

void main() {
  group('Money.parse', () {
    test('целые, дробные, пробелы и запятая', () {
      expect(Money.parse('1500'), 150000);
      expect(Money.parse('1 500,5'), 150050);
      expect(Money.parse('1500.05'), 150005);
      expect(Money.parse('0,1'), 10);
      expect(Money.parse('-20'), -2000);
    });
    test('отказ на неверный ввод и > 2 знаков', () {
      expect(Money.parse(''), isNull);
      expect(Money.parse('abc'), isNull);
      expect(Money.parse('1,234'), isNull);
      expect(Money.parse('1.2.3'), isNull);
    });
    test('нет потерь точности, характерных для double', () {
      // 0.1 + 0.2 в double != 0.3, в тиынах — точно.
      expect(Money.parse('0,1')! + Money.parse('0,2')!, Money.parse('0,3'));
    });
  });

  test('format', () {
    expect(Money.format(123456789), '1 234 567,89 ₸');
    expect(Money.format(100000), '1 000 ₸');
    expect(Money.format(-500), '−5 ₸');
    expect(Money.format(500, showSign: true), '+5 ₸');
    expect(Money.format(100, currency: 'USD'), r'1 $');
  });

  test('toInput ↔ parse — обратимы', () {
    for (final v in [0, 1, 99, 100, 150050, 123456789]) {
      expect(Money.parse(Money.toInput(v)), v);
    }
  });

  test('mulDiv: округление half-up, большие числа без переполнения', () {
    expect(Money.mulDiv(10, 1, 3), 3);
    expect(Money.mulDiv(10, 1, 4), 3); // 2.5 -> 3
    expect(Money.mulDiv(-10, 1, 4), -3);
    expect(Money.applyBps(1000000, 1450), 145000); // 14.5%
    expect(Money.mulDiv(9000000000000000, 3, 3), 9000000000000000);
  });

  test('CurrencyConverter: без курса — null, а не 0', () {
    final c = CurrencyConverter({'USD': 5000000}); // 1 USD = 500 ₸
    expect(c.toKzt(100, 'USD'), 50000);
    expect(c.toKzt(100, 'KZT'), 100);
    expect(c.toKzt(100, 'EUR'), isNull);
  });

  test('Rate', () {
    expect(Rate.format(1450), '14,5%');
    expect(Rate.format(1500), '15%');
    expect(Rate.parse('14,5'), 1450);
  });
}
