import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/investment.dart';
import '../models/transaction.dart';
import '../models/price_point.dart';
import '../services/storage_service.dart';

class InvestmentViewModel extends ChangeNotifier {
  final StorageService _storageService;
  List<Investment> _investments = [];

  InvestmentViewModel(this._storageService) {
    _loadInvestments();
  }

  List<Investment> get investments => _investments;

  double get totalPortfolioValue =>
      _investments.fold(0, (sum, item) => sum + item.currentValue);

  double get totalPortfolioInvested =>
      _investments.fold(0, (sum, item) => sum + item.totalInvested);

  double get totalPortfolioProfit =>
      totalPortfolioValue - totalPortfolioInvested;

  double get totalPortfolioProfitPercent {
    if (totalPortfolioInvested == 0) return 0;
    return (totalPortfolioProfit / totalPortfolioInvested) * 100;
  }

  double get totalPortfolioEffectiveAnnualRate {
    if (totalPortfolioInvested == 0) return 0;
    double weightedSum = 0;
    for (var investment in _investments) {
      weightedSum += investment.effectiveAnnualRate * investment.totalInvested;
    }
    return weightedSum / totalPortfolioInvested;
  }

  void _loadInvestments() {
    _investments = _storageService.getInvestments();
    notifyListeners();
  }

  Future<void> addInvestment(
    String name,
    double amount,
    double price,
    DateTime date,
  ) async {
    final transaction = Transaction(
      id: const Uuid().v4(),
      date: date,
      amount: amount,
      price: price,
      type: TransactionType.buy,
      fees: 0.0,
      notes: 'Initial investment',
    );

    final investment = Investment(
      id: const Uuid().v4(),
      name: name,
      transactions: [transaction],
      currentPrice: price, // Initial current price is the buy price
    );

    await _storageService.addInvestment(investment);
    _loadInvestments();
  }

  Future<void> updateCurrentPrice(String id, double newPrice) async {
    final index = _investments.indexWhere((i) => i.id == id);
    if (index != -1) {
      final investment = _investments[index];
      investment.currentPrice = newPrice;
      investment.priceHistory.add(
        PricePoint(date: DateTime.now(), price: newPrice),
      );
      await _storageService.updateInvestment(investment);
      notifyListeners();
    }
  }

  Future<void> addTransaction(
    String investmentId,
    double amount,
    double price,
    DateTime date,
    TransactionType type, {
    double fees = 0.0,
    String? notes,
  }) async {
    final index = _investments.indexWhere((i) => i.id == investmentId);
    if (index != -1) {
      final investment = _investments[index];
      final transaction = Transaction(
        id: const Uuid().v4(),
        date: date,
        amount: amount,
        price: price,
        type: type,
        fees: fees,
        notes: notes,
      );
      investment.transactions.add(transaction);

      await _storageService.updateInvestment(investment);
      notifyListeners();
    }
  }

  Future<void> deleteInvestment(String id) async {
    await _storageService.deleteInvestment(id);
    _loadInvestments();
  }

  Future<void> deleteTransaction(
    String investmentId,
    String transactionId,
  ) async {
    final index = _investments.indexWhere((i) => i.id == investmentId);
    if (index != -1) {
      final investment = _investments[index];
      investment.transactions.removeWhere((t) => t.id == transactionId);
      await _storageService.updateInvestment(investment);
      notifyListeners();
    }
  }
}
