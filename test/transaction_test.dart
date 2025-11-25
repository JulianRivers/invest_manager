import 'package:flutter_test/flutter_test.dart';
import 'package:invest_manager/models/transaction.dart';
import 'package:invest_manager/models/investment.dart';
import 'package:invest_manager/services/storage_service.dart';

class FakeStorageService implements StorageService {
  @override
  List<Investment> getInvestments() => [];

  @override
  Future<void> updateInvestment(Investment investment) async {}

  @override
  Future<void> deleteInvestment(String id) async {}

  @override
  Future<void> addInvestment(Investment investment) async {}

  @override
  Future<void> init() async {}

  @override
  Investment? getInvestment(String id) => null;
}

void main() {
  group('Transaction Logic', () {
    test('Transaction model should hold new fields', () {
      final t = Transaction(
        id: '1',
        date: DateTime.now(),
        amount: 10,
        price: 100,
        type: TransactionType.buy,
        fees: 5.0,
        notes: 'Test note',
      );

      expect(t.fees, 5.0);
      expect(t.notes, 'Test note');
    });
  });
}
