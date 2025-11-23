import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/investment_viewmodel.dart';

class UpdatePriceView extends StatefulWidget {
  final String investmentId;

  const UpdatePriceView({super.key, required this.investmentId});

  @override
  State<UpdatePriceView> createState() => _UpdatePriceViewState();
}

class _UpdatePriceViewState extends State<UpdatePriceView> {
  final _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-fill with current price
    final viewModel = Provider.of<InvestmentViewModel>(context, listen: false);
    final investment = viewModel.investments.firstWhere(
      (i) => i.id == widget.investmentId,
    );
    _priceController.text = investment.currentPrice.toString();
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Actualizar Precio')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Nuevo Precio Unitario',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final newPrice = double.tryParse(_priceController.text);
                if (newPrice != null) {
                  Provider.of<InvestmentViewModel>(
                    context,
                    listen: false,
                  ).updateCurrentPrice(widget.investmentId, newPrice);
                  Navigator.pop(context);
                }
              },
              child: const Text('Actualizar'),
            ),
          ],
        ),
      ),
    );
  }
}
