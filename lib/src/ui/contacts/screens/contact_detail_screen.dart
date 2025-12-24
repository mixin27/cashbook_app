import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/contacts/models/contact_model.dart';
import '../../../data/contacts/repositories/contacts_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../utils/result.dart' as res;
import '../../core/ui/transaction/transaction_cards.dart';
import '../view_models/contact_detail_view_model.dart';

class ContactDetailScreen extends StatelessWidget {
  final String contactId;

  const ContactDetailScreen({super.key, required this.contactId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<res.Result<ContactModel?>>(
      future: context.read<ContactsRepository>().getContactById(contactId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final result = snapshot.data;
        if (result == null) {
          return const Scaffold(
            body: Center(child: Text('Error loading contact')),
          );
        }

        return switch (result) {
          res.Ok<ContactModel?>(value: final contact) =>
            contact != null
                ? ChangeNotifierProvider(
                    create: (context) => ContactDetailViewModel(
                      repository: context.read<ContactsRepository>(),
                      contactId: contact.id,
                    ),
                    child: _ContactDetailView(contact: contact),
                  )
                : Scaffold(
                    appBar: AppBar(title: const Text('Contact')),
                    body: const Center(child: Text('Contact not found')),
                  ),
          res.Error<ContactModel?>() => Scaffold(
            appBar: AppBar(title: const Text('Contact')),
            body: Center(child: Text('Error: ${result.error}')),
          ),
        };
      },
    );
  }
}

class _ContactDetailView extends StatelessWidget {
  final ContactModel contact;

  const _ContactDetailView({required this.contact});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ContactDetailViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(contact.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.push(
                '/books/${contact.bookId}/contacts/${contact.id}/edit',
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteDialog(context),
          ),
        ],
      ),
      body: FutureBuilder<res.Result<ContactStats>>(
        future: viewModel.getStats(),
        builder: (context, statsSnapshot) {
          final statsResult = statsSnapshot.data;
          final ContactStats? stats = statsResult is res.Ok<ContactStats>
              ? statsResult.value
              : null;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Contact info card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 40,
                          child: Text(
                            contact.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(Icons.person, 'Name', contact.name),
                      if (contact.phone != null) ...[
                        const Divider(height: 24),
                        _buildInfoRow(
                          Icons.phone,
                          'Phone',
                          contact.phone!,
                          onTap: () {
                            // todo(mixin27): Launch phone dialer
                          },
                        ),
                      ],
                      if (contact.email != null) ...[
                        const Divider(height: 24),
                        _buildInfoRow(
                          Icons.email,
                          'Email',
                          contact.email!,
                          onTap: () {
                            // todo(mixin27): Launch email
                          },
                        ),
                      ],
                      if (contact.address != null) ...[
                        const Divider(height: 24),
                        _buildInfoRow(
                          Icons.location_on,
                          'Address',
                          contact.address!,
                          onTap: () {
                            // todo(mixin27): Open maps
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Statistics card
              if (stats != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statistics',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                              context,
                              'Transactions',
                              stats.transactionCount.toString(),
                              Icons.receipt_long,
                            ),
                            _buildStatItem(
                              context,
                              'Income',
                              stats.totalIncome.toStringAsFixed(2),
                              Icons.arrow_downward,
                              color: Colors.green,
                            ),
                            _buildStatItem(
                              context,
                              'Expense',
                              stats.totalExpense.toStringAsFixed(2),
                              Icons.arrow_upward,
                              color: Colors.red,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: stats.balance >= 0
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Balance',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                stats.balance.toStringAsFixed(2),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: stats.balance >= 0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Transactions section
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Recent Transactions',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const Divider(height: 1),
                    FutureBuilder<res.Result<List<TransactionWithDetails>>>(
                      future: viewModel.getTransactions(),
                      builder: (context, transSnapshot) {
                        if (transSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final transResult = transSnapshot.data;
                        final transactions =
                            transResult is res.Ok<List<TransactionWithDetails>>
                            ? transResult.value
                            : <TransactionWithDetails>[];

                        if (transactions.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: Text('No transactions yet')),
                          );
                        }

                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: transactions.length > 5
                              ? 5
                              : transactions.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = transactions[index];
                            return TransactionCardMaterial3(
                              transaction: item,
                              bookId: contact.bookId,
                              onTap: () {
                                context.pushNamed(
                                  'transaction-detail',
                                  pathParameters: {
                                    'bookId': item.transaction.bookId,
                                    'transactionId': item.transaction.id,
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                    if (stats != null && stats.transactionCount > 5)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: TextButton(
                            onPressed: () {
                              context.push(
                                '/books/${contact.bookId}/transactions',
                              );
                            },
                            child: const Text('View all transactions'),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? color,
  }) {
    return Column(
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Future<void> _showDeleteDialog(BuildContext context) async {
    final viewModel = context.read<ContactDetailViewModel>();
    final statsResult = await viewModel.getStats();

    if (!context.mounted) return;

    if (statsResult is res.Ok<ContactStats>) {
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
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Are you sure you want to delete "${contact.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await viewModel.deleteContactCommand.execute();
      if (viewModel.deleteContactCommand.completed && context.mounted) {
        context.pop();
      } else if (viewModel.deleteContactCommand.error && context.mounted) {
        final result = viewModel.deleteContactCommand.result;
        final error = result is res.Error ? result.error : 'Unknown error';

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $error')));
      }
    }
  }
}
