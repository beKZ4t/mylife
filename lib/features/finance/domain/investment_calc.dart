import '../../../core/money/money.dart';
import '../../../data/database/app_database.dart';
import 'ledger.dart';

class PositionSummary {
  const PositionSummary({
    required this.quantity,
    required this.costBasis,
    required this.realizedPnl,
    required this.totalBought,
    required this.fees,
    required this.dividends,
    required this.marketValue,
  });

  /// Количество ×10 000.
  final int quantity;

  /// Себестоимость оставшихся бумаг (с комиссиями покупки).
  final int costBasis;

  /// Реализованная прибыль/убыток (метод средней цены).
  final int realizedPnl;
  final int totalBought;
  final int fees;
  final int dividends;

  /// Рыночная стоимость; null — текущая цена не указана пользователем.
  final int? marketValue;

  /// Средняя цена покупки за 1 бумагу.
  int get averagePrice =>
      quantity == 0
          ? 0
          : Money.mulDiv(costBasis, InvestmentMath.qtyScale, quantity);

  /// Нереализованная прибыль; null — нет текущей цены.
  int? get unrealizedPnl => marketValue == null ? null : marketValue! - costBasis;

  /// Полный результат: реализованная + нереализованная + дивиденды.
  int? get totalReturn =>
      unrealizedPnl == null ? null : realizedPnl + unrealizedPnl! + dividends;

  double? get returnRatio {
    final tr = totalReturn;
    if (tr == null || totalBought <= 0) return null;
    return tr / totalBought;
  }
}

class InvestmentCalc {
  InvestmentCalc._();

  /// Пересчёт позиции методом средней цены.
  /// Бросает [StateError], если продаётся больше, чем есть.
  static PositionSummary summarize(
    InvestmentPosition p,
    Iterable<InvestmentTransaction> txs,
    Iterable<Dividend> divs,
  ) {
    final sorted = txs.toList()
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    var qty = 0;
    var cost = 0;
    var realized = 0;
    var bought = 0;
    var fees = 0;
    for (final t in sorted) {
      final gross = InvestmentMath.gross(t.quantity, t.price);
      fees += t.fee;
      if (t.type == 'buy') {
        qty += t.quantity;
        cost += gross + t.fee;
        bought += gross + t.fee;
      } else {
        if (t.quantity > qty) {
          throw StateError('Продажа превышает количество бумаг в позиции');
        }
        // Доля себестоимости, уходящая с проданными бумагами.
        final costOut = qty == 0
            ? 0
            : (BigInt.from(cost) * BigInt.from(t.quantity) ~/ BigInt.from(qty))
                .toInt();
        realized += gross - t.fee - costOut;
        cost -= costOut;
        qty -= t.quantity;
        if (qty == 0) cost = 0;
      }
    }
    var dividends = 0;
    for (final d in divs) {
      dividends += d.amount;
    }
    final mv = p.currentPrice == null
        ? null
        : InvestmentMath.gross(qty, p.currentPrice!);
    return PositionSummary(
      quantity: qty,
      costBasis: cost,
      realizedPnl: realized,
      totalBought: bought,
      fees: fees,
      dividends: dividends,
      marketValue: mv,
    );
  }

  /// Проверка: можно ли продать [quantity] при текущих операциях.
  static bool canSell(Iterable<InvestmentTransaction> txs, int quantity) {
    var q = 0;
    for (final t in txs) {
      q += t.type == 'buy' ? t.quantity : -t.quantity;
    }
    return quantity <= q;
  }

  static String formatQty(int q) {
    final whole = q ~/ InvestmentMath.qtyScale;
    final frac = q % InvestmentMath.qtyScale;
    if (frac == 0) return '$whole';
    return '$whole,${frac.toString().padLeft(4, '0').replaceAll(RegExp(r'0+$'), '')}';
  }

  static int? parseQty(String s) {
    final t = s.trim().replaceAll(',', '.').replaceAll(' ', '');
    if (!RegExp(r'^\d+(\.\d{0,4})?$').hasMatch(t)) return null;
    final parts = t.split('.');
    final whole = int.parse(parts[0]);
    final frac = parts.length > 1 && parts[1].isNotEmpty
        ? int.parse(parts[1].padRight(4, '0'))
        : 0;
    final v = whole * InvestmentMath.qtyScale + frac;
    return v > 0 ? v : null;
  }
}
