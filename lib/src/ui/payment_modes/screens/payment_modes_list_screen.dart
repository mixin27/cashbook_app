import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../../../utils/result.dart' as res;
import '../view_models/payment_modes_list_view_model.dart';
import '../../core/theme/app_theme.dart';

class PaymentModesListScreen extends StatelessWidget {
  final String bookId;

  const PaymentModesListScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PaymentModesListViewModel(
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
    final viewModel = context.watch<PaymentModesListViewModel>();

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
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                          context.push(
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
          context.push('/book/${viewModel.bookId}/payment-modes/add');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    PaymentModeModel mode,
  ) async {
    final viewModel = context.read<PaymentModesListViewModel>();

    final statsResult = await viewModel.getStats(mode.id);

    if (!context.mounted) return;

    if (statsResult is res.Ok<PaymentModeStats>) {
      final stats = statsResult.value;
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
    } else if (statsResult is res.Error) {
      final error = (statsResult as res.Error).error;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error fetching stats: $error')));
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
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.expenseColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await viewModel.deletePaymentModeCommand.execute(mode.id);
      if (viewModel.deletePaymentModeCommand.error && context.mounted) {
        final result = viewModel.deletePaymentModeCommand.result;
        final error = result is res.Error ? result.error : 'Unknown error';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $error')));
      }
    }
  }
}
