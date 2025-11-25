import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../viewmodels/investment_viewmodel.dart';
import '../models/transaction.dart';
import 'update_price_view.dart';

class InvestmentDetailView extends StatelessWidget {
  final String investmentId;

  const InvestmentDetailView({super.key, required this.investmentId});

  @override
  Widget build(BuildContext context) {
    return Consumer<InvestmentViewModel>(
      builder: (context, viewModel, child) {
        final investment = viewModel.investments.firstWhere(
          (i) => i.id == investmentId,
          orElse: () => throw Exception('Investment not found'),
        );

        // Prepare spots for the chart
        final spots = investment.priceHistory.asMap().entries.map((e) {
          return FlSpot(e.key.toDouble(), e.value.price);
        }).toList();

        final sortedTransactions = List<Transaction>.from(
          investment.transactions,
        )..sort((a, b) => b.date.compareTo(a.date));

        return Scaffold(
          appBar: AppBar(
            title: Text(investment.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Eliminar Inversión'),
                      content: const Text(
                        '¿Estás seguro de que quieres eliminar esta inversión?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Eliminar'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await viewModel.deleteInvestment(investmentId);
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              _buildStatRow(
                                'Valor Actual',
                                '\$${investment.currentValue.toStringAsFixed(2)}',
                              ),
                              _buildStatRow(
                                'Total Invertido',
                                '\$${investment.totalInvested.toStringAsFixed(2)}',
                              ),
                              _buildStatRow(
                                'Ganancia/Pérdida',
                                '\$${investment.profit.toStringAsFixed(2)} (${investment.profitPercent.toStringAsFixed(2)}%)',
                                color: investment.profit >= 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              _buildStatRow(
                                'Rendimiento E.A.',
                                '${investment.effectiveAnnualRate.toStringAsFixed(2)}%',
                                color: investment.effectiveAnnualRate >= 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              _buildStatRow(
                                'Precio Actual Unitario',
                                '\$${investment.currentPrice.toStringAsFixed(2)}',
                              ),
                              _buildStatRow(
                                'Cantidad Total',
                                '${investment.totalQuantity.toStringAsFixed(4)}',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (spots.isNotEmpty) ...[
                        const Text(
                          'Historial de Precios',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(
                          height: 200,
                          child: LineChart(
                            LineChartData(
                              gridData: const FlGridData(show: false),
                              titlesData: const FlTitlesData(show: false),
                              borderData: FlBorderData(show: true),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: spots,
                                  isCurved: true,
                                  color: Colors.blue,
                                  barWidth: 3,
                                  isStrokeCapRound: true,
                                  dotData: const FlDotData(show: false),
                                  belowBarData: BarAreaData(show: false),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UpdatePriceView(
                                    investmentId: investmentId,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Actualizar Precio'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              _showAddTransactionDialog(
                                context,
                                viewModel,
                                investmentId,
                              );
                            },
                            child: const Text('Agregar Compra/Venta'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Historial de Transacciones',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final transaction = sortedTransactions[index];

                    return ListTile(
                      leading: Icon(
                        transaction.type == TransactionType.buy
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: transaction.type == TransactionType.buy
                            ? Colors.red
                            : Colors.green,
                      ),
                      title: Text(
                        '${transaction.type == TransactionType.buy ? 'Compra' : 'Venta'} - ${transaction.amount} unidades',
                      ),
                      subtitle: Text(
                        'Precio: \$${transaction.price} - ${DateFormat('yyyy-MM-dd').format(transaction.date)}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.grey),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Eliminar Transacción'),
                              content: const Text(
                                '¿Estás seguro de que quieres eliminar esta transacción?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await viewModel.deleteTransaction(
                              investmentId,
                              transaction.id,
                            );
                          }
                        },
                      ),
                    );
                  }, childCount: sortedTransactions.length),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 16.0)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  void _showAddTransactionDialog(
    BuildContext context,
    InvestmentViewModel viewModel,
    String investmentId,
  ) {
    final amountController = TextEditingController();
    final priceController = TextEditingController();
    final feesController = TextEditingController(text: '0.0');
    final notesController = TextEditingController();
    TransactionType type = TransactionType.buy;
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Calculate total
            double amount = double.tryParse(amountController.text) ?? 0;
            double price = double.tryParse(priceController.text) ?? 0;
            double fees = double.tryParse(feesController.text) ?? 0;
            double total = (amount * price) + fees;

            return AlertDialog(
              title: const Text('Agregar Transacción'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButton<TransactionType>(
                      value: type,
                      onChanged: (TransactionType? newValue) {
                        setState(() {
                          type = newValue!;
                        });
                      },
                      items: TransactionType.values.map((
                        TransactionType classType,
                      ) {
                        return DropdownMenuItem<TransactionType>(
                          value: classType,
                          child: Text(
                            classType == TransactionType.buy
                                ? 'Compra'
                                : 'Venta',
                          ),
                        );
                      }).toList(),
                    ),
                    TextField(
                      controller: amountController,
                      decoration: const InputDecoration(labelText: 'Cantidad'),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                    TextField(
                      controller: priceController,
                      decoration: const InputDecoration(
                        labelText: 'Precio Unitario',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                    TextField(
                      controller: feesController,
                      decoration: const InputDecoration(
                        labelText: 'Comisiones',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(labelText: 'Notas'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          'Fecha: ${DateFormat('yyyy-MM-dd').format(selectedDate)}',
                        ),
                        IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setState(() {
                                selectedDate = picked;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Total: \$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () {
                    final amount = double.tryParse(amountController.text);
                    final price = double.tryParse(priceController.text);
                    final fees = double.tryParse(feesController.text) ?? 0.0;

                    if (amount != null && price != null) {
                      viewModel.addTransaction(
                        investmentId,
                        amount,
                        price,
                        selectedDate,
                        type,
                        fees: fees,
                        notes: notesController.text,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
