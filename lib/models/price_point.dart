import 'package:hive/hive.dart';

part 'price_point.g.dart';

@HiveType(typeId: 3)
class PricePoint {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final double price;

  PricePoint({required this.date, required this.price});
}
