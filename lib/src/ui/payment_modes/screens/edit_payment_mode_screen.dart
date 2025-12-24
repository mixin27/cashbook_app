import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../../../utils/result.dart';
import '../view_models/edit_payment_mode_view_model.dart';

class EditPaymentModeScreen extends StatelessWidget {
  final String bookId;
  final String? paymentModeId;

  const EditPaymentModeScreen({
    super.key,
    required this.bookId,
    this.paymentModeId,
  });

  @override
  Widget build(BuildContext context) {
    if (paymentModeId == null) {
      return ChangeNotifierProvider(
        create: (context) => EditPaymentModeViewModel(
          repository: context.read<PaymentModesRepository>(),
          bookId: bookId,
          paymentModeId: null,
        ),
        child: const _EditPaymentModeScreenContent(isEditing: false),
      );
    }

    return FutureBuilder<Result<PaymentModeModel?>>(
      future: context.read<PaymentModesRepository>().getPaymentModeById(
        paymentModeId!,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final result = snapshot.data;
        return switch (result) {
          Ok<PaymentModeModel?>(value: final mode) =>
            mode != null
                ? ChangeNotifierProvider(
                    create: (context) => EditPaymentModeViewModel(
                      repository: context.read<PaymentModesRepository>(),
                      bookId: bookId,
                      paymentModeId: paymentModeId,
                    )..loadPaymentModeCommand.execute(),
                    child: const _EditPaymentModeScreenContent(isEditing: true),
                  )
                : const Scaffold(
                    body: Center(child: Text('Payment mode not found')),
                  ),
          Error<PaymentModeModel?>() => Scaffold(
            body: Center(child: Text('Error: ${result.error}')),
          ),
          null => const Scaffold(
            body: Center(child: Text('Error loading payment mode')),
          ),
        };
      },
    );
  }
}

class _EditPaymentModeScreenContent extends StatefulWidget {
  final bool isEditing;
  const _EditPaymentModeScreenContent({required this.isEditing});

  @override
  State<_EditPaymentModeScreenContent> createState() =>
      _EditPaymentModeScreenContentState();
}

class _EditPaymentModeScreenContentState
    extends State<_EditPaymentModeScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  bool _initialLoad = true;

  final List<String> _iconOptions = [
    '💳',
    '💵',
    '💰',
    '🏦',
    '📱',
    '🪙',
    '💸',
    '🏧',
    '📲',
    '💶',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EditPaymentModeViewModel>();

    if (widget.isEditing &&
        _initialLoad &&
        !viewModel.loadPaymentModeCommand.running &&
        !viewModel.loadPaymentModeCommand.error) {
      if (viewModel.name.isNotEmpty) _nameController.text = viewModel.name;
      _initialLoad = false;
    }

    // Error handling for save
    if (viewModel.savePaymentModeCommand.error) {
      final result = viewModel.savePaymentModeCommand.result;
      // Cast to Error to access error property
      final errorInfo = result is Error ? result.error : 'Unknown error';

      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $errorInfo')));
        viewModel.savePaymentModeCommand.clearResult();
      });
    }

    if (viewModel.savePaymentModeCommand.completed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          viewModel.savePaymentModeCommand.clearResult();
          context.pop();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Payment Mode' : 'Add Payment Mode',
        ),
      ),
      body: viewModel.loadPaymentModeCommand.running
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: viewModel.setName,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  Text('Icon', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _iconOptions.map((icon) {
                      final isSelected = icon == viewModel.icon;
                      return InkWell(
                        onTap: () {
                          viewModel.setIcon(icon);
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey,
                              width: isSelected ? 3 : 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              icon,
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: viewModel.savePaymentModeCommand.running
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              viewModel.savePaymentModeCommand.execute();
                            }
                          },
                    child: viewModel.savePaymentModeCommand.running
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                ],
              ),
            ),
    );
  }
}
