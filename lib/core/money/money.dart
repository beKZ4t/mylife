/// Денежные значения хранятся в минимальных единицах (тиын/цент) как `int`.
/// 1 ₸ = 100 тиын. Никаких double в денежной арифметике.
class Money {
  Money._();

  static const int scale = 100;

  static const Map<String, String> symbols = {
    'KZT': '₸',
    'USD': r'$',
    'EUR': '€',
    'RUB': '₽',
  };

  static const List<String> supportedCurrencies = ['KZT', 'USD', 'EUR', 'RUB'];

  static String symbol(String currency) => symbols[currency] ?? currency;

  /// Форматирует минимальные единицы: 123456789 -> «1 234 567,89 ₸».
  /// Дробная часть показывается, только если она не нулевая.
  static String format(int minor,
      {String currency = 'KZT', bool showSign = false, bool compact = false}) {
    final negative = minor < 0;
    final abs = minor.abs();
    final whole = abs ~/ scale;
    final frac = abs % scale;
    String body;
    if (compact && whole >= 1000000) {
      final m = whole / 1000000; // только для отображения
      body = '${m.toStringAsFixed(m >= 100 ? 0 : 1).replaceAll('.', ',')} млн';
    } else {
      body = _group(whole);
      if (frac != 0) body = '$body,${frac.toString().padLeft(2, '0')}';
    }
    final sign = negative ? '−' : (showSign && minor > 0 ? '+' : '');
    return '$sign$body ${symbol(currency)}';
  }

  static String _group(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  /// Значение для поля ввода без символа валюты: 150050 -> «1500,50».
  static String toInput(int minor) {
    final negative = minor < 0;
    final abs = minor.abs();
    final whole = abs ~/ scale;
    final frac = abs % scale;
    final s = frac == 0 ? '$whole' : '$whole,${frac.toString().padLeft(2, '0')}';
    return negative ? '-$s' : s;
  }

  /// Парсит пользовательский ввод в минимальные единицы без потери точности.
  /// Поддерживает пробелы как разделители тысяч, «,» или «.» как дробную часть.
  /// Возвращает null при некорректном вводе или более чем 2 знаках после запятой.
  static int? parse(String? input) {
    if (input == null) return null;
    var s = input.replaceAll(RegExp(r'[\s ₸$€₽]'), '');
    if (s.isEmpty) return null;
    var negative = false;
    if (s.startsWith('-') || s.startsWith('−')) {
      negative = true;
      s = s.substring(1);
    }
    s = s.replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d{0,2})?$').hasMatch(s)) return null;
    final parts = s.split('.');
    final whole = int.parse(parts[0]);
    var frac = 0;
    if (parts.length == 2 && parts[1].isNotEmpty) {
      frac = int.parse(parts[1].padRight(2, '0'));
    }
    final v = whole * scale + frac;
    return negative ? -v : v;
  }

  /// Умножение суммы на ставку в базисных пунктах (1% = 100 б.п.)
  /// с банковским округлением до ближайшей единицы (half-up).
  static int applyBps(int minor, int bps) => mulDiv(minor, bps, 10000);

  /// (a * b) / c с округлением half-up, только целочисленно.
  static int mulDiv(int a, int b, int c) {
    if (c == 0) throw ArgumentError('division by zero');
    final big = BigInt.from(a) * BigInt.from(b);
    final cb = BigInt.from(c);
    final q = big ~/ cb;
    final r = big.remainder(cb);
    final twice = r.abs() * BigInt.two;
    var result = q;
    if (twice >= cb.abs()) {
      result += (big.isNegative != cb.isNegative) ? -BigInt.one : BigInt.one;
    }
    return result.toInt();
  }
}

/// Курсы валют задаются пользователем вручную (интернет не нужен).
/// rate = сколько тиын стоит 1 единица валюты × 10 000 (KZT за 1 ед. × 10^4).
class CurrencyConverter {
  CurrencyConverter(this.ratesToKzt);

  /// Ключ — код валюты, значение — курс в KZT × 10 000.
  final Map<String, int> ratesToKzt;

  static const rateScale = 10000;

  bool canConvert(String currency) =>
      currency == 'KZT' || ratesToKzt.containsKey(currency);

  /// Переводит сумму (минимальные единицы валюты) в тиын.
  /// Возвращает null, если курс не задан — такая сумма не должна молча
  /// превращаться в ноль.
  int? toKzt(int minor, String currency) {
    if (currency == 'KZT') return minor;
    final rate = ratesToKzt[currency];
    if (rate == null) return null;
    return Money.mulDiv(minor, rate, rateScale);
  }
}

/// Процентная ставка: хранится в базисных пунктах.
class Rate {
  Rate._();
  static String format(int bps) {
    final whole = bps ~/ 100;
    final frac = bps % 100;
    return frac == 0
        ? '$whole%'
        : '$whole,${frac.toString().padLeft(2, '0').replaceAll(RegExp(r'0$'), '')}%';
  }

  static String toInput(int bps) => format(bps).replaceAll('%', '');

  static int? parse(String? s) => Money.parse(s); // та же точность: 2 знака
}
