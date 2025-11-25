import 'package:hive/hive.dart';
import 'dart:math';
import 'transaction.dart';
import 'price_point.dart';

part 'investment.g.dart';

@HiveType(typeId: 2)
class Investment {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2, defaultValue: [])
  final List<Transaction> transactions;

  @HiveField(3, defaultValue: 0.0)
  double currentPrice;

  @HiveField(4)
  List<PricePoint> priceHistory;

  Investment({
    required this.id,
    required this.name,
    required this.transactions,
    required this.currentPrice,
    List<PricePoint>? priceHistory,
  }) : priceHistory = priceHistory ?? [];

  double get totalQuantity {
    double quantity = 0;
    for (var t in transactions) {
      if (t.type == TransactionType.buy) {
        quantity += t.amount;
      } else {
        quantity -= t.amount;
      }
    }
    return quantity;
  }

  double get totalInvested {
    double invested = 0;
    for (var t in transactions) {
      if (t.type == TransactionType.buy) {
        invested += t.amount * t.price;
      } else {
        // When selling, we reduce the invested amount proportionally?
        // Or we just track cash flow?
        // Simple approach: Total Cost Basis.
        // For simplicity in this MVP: Sum of (Buy Amount * Buy Price) - Sum of (Sell Amount * Sell Price)
        // But usually we want to track the cost basis of the *remaining* shares.
        // Let's stick to a simple weighted average cost logic if needed, or just simple cash flow for now.
        // User asked for "yield expressed in E.A.".
        // Let's calculate the internal rate of return (IRR) or a simple ROI based on current value vs cost.

        // Let's use Average Cost Basis.
      }
    }
    // Simplified: Cost of currently held assets.
    // Average Buy Price * Current Quantity.

    double totalBuyAmount = 0;
    double totalBuyCost = 0;
    for (var t in transactions) {
      if (t.type == TransactionType.buy) {
        totalBuyAmount += t.amount;
        totalBuyCost += t.amount * t.price;
      }
    }

    if (totalBuyAmount == 0) return 0;
    double avgPrice = totalBuyCost / totalBuyAmount;
    return avgPrice * totalQuantity;
  }

  double get currentValue => totalQuantity * currentPrice;

  double get profit => currentValue - totalInvested;

  double get profitPercent {
    if (totalInvested == 0) return 0;
    return (profit / totalInvested) * 100;
  }

  // E.A. (Effective Annual) calculation
  // This is complex with multiple transactions.
  // A simple approximation is: (Current Value / Total Invested)^(365 / Days since weighted average date) - 1
  double get effectiveAnnualRate {
    if (totalInvested == 0 || totalQuantity == 0) return 0;

    // Calculate weighted average date of investment
    double weightedTimeSum = 0;
    double totalWeight = 0;
    DateTime now = DateTime.now();

    for (var t in transactions) {
      if (t.type == TransactionType.buy) {
        int daysAgo = now.difference(t.date).inDays;
        // Avoid division by zero or negative days if future date (unlikely)
        if (daysAgo < 1) daysAgo = 1;

        weightedTimeSum += (t.amount * t.price) * daysAgo;
        totalWeight += (t.amount * t.price);
      }
    }

    if (totalWeight == 0) return 0;

    double avgDaysHeld = weightedTimeSum / totalWeight;
    if (avgDaysHeld < 1) avgDaysHeld = 1;

    double totalReturn = currentValue / totalInvested;

    // Formula: (Total Return)^(365 / Avg Days) - 1
    return (pow(totalReturn, 365 / avgDaysHeld) - 1) * 100;
  }
}
