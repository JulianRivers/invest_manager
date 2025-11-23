import 'package:hive_flutter/hive_flutter.dart';
import '../models/investment.dart';
import '../models/transaction.dart';

import '../models/price_point.dart';

class StorageService {
  static const String _boxName = 'investments';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(InvestmentAdapter());
    Hive.registerAdapter(PricePointAdapter());
    await Hive.openBox<Investment>(_boxName);
  }

  Box<Investment> get _box => Hive.box<Investment>(_boxName);

  List<Investment> getInvestments() {
    return _box.values.toList();
  }

  Future<void> addInvestment(Investment investment) async {
    await _box.put(investment.id, investment);
  }

  Future<void> updateInvestment(Investment investment) async {
    await _box.put(investment.id, investment);
  }

  Future<void> deleteInvestment(String id) async {
    await _box.delete(id);
  }

  Investment? getInvestment(String id) {
    return _box.get(id);
  }
}
