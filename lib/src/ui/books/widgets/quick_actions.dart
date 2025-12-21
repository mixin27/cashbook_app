import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/constants/app_constants.dart';

class QuickActions extends StatelessWidget {
  final String bookId;
  final String bookName;

  const QuickActions({super.key, required this.bookId, required this.bookName});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.add_circle_outline,
                label: 'Add Income',
                color: Colors.green,
                onTap: () {
                  context.push(
                    '/books/$bookId/transactions/add?type=${AppConstants.transactionTypeIncome}',
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ActionCard(
                icon: Icons.remove_circle_outline,
                label: 'Add Expense',
                color: Colors.red,
                onTap: () {
                  context.push(
                    '/books/$bookId/transactions/add?type=${AppConstants.transactionTypeExpense}',
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.category_outlined,
                label: 'Categories',
                color: Colors.teal,
                onTap: () {
                  context.push('/books/$bookId/categories');
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ActionCard(
                icon: Icons.contacts_outlined,
                label: 'Contacts',
                color: Colors.indigo,
                onTap: () {
                  context.push('/books/$bookId/contacts');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.filter_list,
                label: 'Filter',
                color: Colors.blue,
                onTap: () {
                  context.push('/books/$bookId/transactions');
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ActionCard(
                icon: Icons.file_download,
                label: 'Export',
                color: Colors.orange,
                onTap: () {
                  context.push('/books/$bookId/reports?bookName=$bookName');
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
