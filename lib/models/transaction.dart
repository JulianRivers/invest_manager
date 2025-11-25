import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  buy,
  @HiveField(1)
  sell,
}

@HiveType(typeId: 1)
class Transaction {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final double amount; // Quantity of assets

  @HiveField(3)
  final double price; // Price per unit

  @HiveField(4, defaultValue: TransactionType.buy)
  final TransactionType type;

  @HiveField(5, defaultValue: 0.0)
  final double fees;

  @HiveField(6)
  final String? notes;

  Transaction({
    required this.id,
    required this.date,
    required this.amount,
    required this.price,
    required this.type,
    this.fees = 0.0,
    this.notes,
  });
}
