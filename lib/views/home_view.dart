import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/investment_viewmodel.dart';
import 'add_investment_view.dart';
import 'investment_detail_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestor de Inversiones')),
      body: Consumer<InvestmentViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.investments.isEmpty) {
            return const Center(child: Text('No hay inversiones. Agrega una!'));
          }
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16.0),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Valor Total del Portafolio',
                        style: TextStyle(fontSize: 18),
                      ),
                      Text(
                        '\$${viewModel.totalPortfolioValue.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text('Invertido'),
                              Text(
                                '\$${viewModel.totalPortfolioInvested.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('Ganancia'),
                              Text(
                                '\$${viewModel.totalPortfolioProfit.toStringAsFixed(2)} (${viewModel.totalPortfolioProfitPercent.toStringAsFixed(2)}%)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: viewModel.totalPortfolioProfit >= 0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('E.A. Total'),
                              Text(
                                '${viewModel.totalPortfolioEffectiveAnnualRate.toStringAsFixed(2)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      viewModel
                                              .totalPortfolioEffectiveAnnualRate >=
                                          0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: viewModel.investments.length,
                  itemBuilder: (context, index) {
                    final investment = viewModel.investments[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: ListTile(
                        title: Text(
                          investment.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Valor Actual: \$${investment.currentValue.toStringAsFixed(2)}',
                            ),
                            Text(
                              'Rendimiento E.A.: ${investment.effectiveAnnualRate.toStringAsFixed(2)}%',
                              style: TextStyle(
                                color: investment.effectiveAnnualRate >= 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            Text(
                              'Ganancia/Pérdida: ${investment.profitPercent.toStringAsFixed(2)}%',
                              style: TextStyle(
                                color: investment.profitPercent >= 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InvestmentDetailView(
                                investmentId: investment.id,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddInvestmentView()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
