import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../view_models/payment_modes_view_model.dart';

class PaymentModesListScreen extends StatelessWidget {
  final String bookId;

  const PaymentModesListScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PaymentModesViewModel(
        repository: context.read<PaymentModesRepository>(),
        bookId: bookId,
      ),
      child: const _PaymentModesListView(),
    );
  }
}

class _PaymentModesListView extends StatelessWidget {
  const _PaymentModesListView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PaymentModesViewModel>();

    return Scaffold(
      body: StreamBuilder<List<PaymentModeModel>>(
        stream: viewModel.watchPaymentModes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final paymentModes = snapshot.data ?? [];

          if (paymentModes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.payment_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No payment modes yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text('Tap + to add a payment mode'),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: paymentModes.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final mode = paymentModes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      mode.icon,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  title: Text(mode.name),
                  subtitle: mode.isDefault ? const Text('Default') : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          context.go(
                            '/book/${viewModel.bookId}/payment-modes/${mode.id}/edit',
                          );
                        },
                      ),
                      if (!mode.isDefault)
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _showDeleteDialog(context, mode),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // context.goToAddPaymentMode(viewModel.bookId);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    PaymentModeModel mode,
  ) async {
    final viewModel = context.read<PaymentModesViewModel>();

    final stats = await viewModel.getStats(mode.id);

    if (!context.mounted) return;

    if (stats.transactionCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cannot delete. Used in ${stats.transactionCount} transactions',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Payment Mode'),
        content: Text('Are you sure you want to delete "${mode.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await viewModel.deletePaymentMode(mode.id);
    }
  }
}
