/// Один элемент баланса: актив или обязательство, в исходной валюте.
class BalanceItem {
  const BalanceItem({
    required this.group,
    required this.title,
    required this.amount,
    required this.currency,
  });

  /// cash | bank | deposits | investments | receivables |
  /// loans | installments | payables
  final String group;
  final String title;
  final int amount;
  final String currency;
}

class NetWorthResult {
  const NetWorthResult({
    required this.assetsByGroup,
    required this.liabilitiesByGroup,
    required this.excluded,
  });

  final Map<String, int> assetsByGroup;
  final Map<String, int> liabilitiesByGroup;

  /// Элементы, которые не удалось перевести в KZT (нет курса).
  final List<BalanceItem> excluded;

  int get assets => assetsByGroup.values.fold(0, (a, b) => a + b);
  int get liabilities => liabilitiesByGroup.values.fold(0, (a, b) => a + b);

  /// Net Worth = Assets − Liabilities.
  int get netWorth => assets - liabilities;
}

class NetWorthCalc {
  NetWorthCalc._();

  static const assetGroups = {
    'cash': 'Наличные',
    'bank': 'Банковские счета',
    'deposits': 'Депозиты',
    'investments': 'Акции и инвестиции',
    'receivables': 'Мне должны',
  };

  static const liabilityGroups = {
    'loans': 'Кредиты',
    'installments': 'Рассрочки',
    'payables': 'Мои долги',
  };

  /// Каждый объект попадает ровно в одну группу — двойного учёта нет:
  /// депозит не является счётом, Отбасы — это депозит, долг — либо
  /// актив (мне должны), либо обязательство (я должен).
  static NetWorthResult compute(
    List<BalanceItem> assets,
    List<BalanceItem> liabilities,
    int? Function(int amount, String currency) toKzt,
  ) {
    final a = {for (final k in assetGroups.keys) k: 0};
    final l = {for (final k in liabilityGroups.keys) k: 0};
    final excluded = <BalanceItem>[];
    for (final i in assets) {
      final v = toKzt(i.amount, i.currency);
      if (v == null) {
        excluded.add(i);
        continue;
      }
      a[i.group] = (a[i.group] ?? 0) + v;
    }
    for (final i in liabilities) {
      final v = toKzt(i.amount, i.currency);
      if (v == null) {
        excluded.add(i);
        continue;
      }
      l[i.group] = (l[i.group] ?? 0) + v;
    }
    return NetWorthResult(
        assetsByGroup: a, liabilitiesByGroup: l, excluded: excluded);
  }
}
