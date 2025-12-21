import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../view_models/payment_modes_view_model.dart';

class EditPaymentModeScreen extends StatefulWidget {
  final String paymentModeId;

  const EditPaymentModeScreen({super.key, required this.paymentModeId});

  @override
  State<EditPaymentModeScreen> createState() => _EditPaymentModeScreenState();
}

class _EditPaymentModeScreenState extends State<EditPaymentModeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedIcon = '💳';
  bool _isLoading = true;
  String? _bookId;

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
  void initState() {
    super.initState();
    _loadPaymentMode();
  }

  Future<void> _loadPaymentMode() async {
    final repository = context.read<PaymentModesRepository>();
    final mode = await repository.getPaymentModeById(widget.paymentModeId);

    if (mode != null && mounted) {
      setState(() {
        _nameController.text = mode.name;
        _selectedIcon = mode.icon;
        _bookId = mode.bookId;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _bookId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ChangeNotifierProvider(
      create: (context) => PaymentModesViewModel(
        repository: context.read<PaymentModesRepository>(),
        bookId: _bookId!,
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit Payment Mode')),
        body: Consumer<PaymentModesViewModel>(
          builder: (context, viewModel, _) {
            return Form(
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
                      final isSelected = icon == _selectedIcon;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedIcon = icon;
                          });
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
                    onPressed: viewModel.isLoading
                        ? null
                        : () => _save(context),
                    child: viewModel.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<PaymentModesViewModel>();

    try {
      await viewModel.updatePaymentMode(
        paymentModeId: widget.paymentModeId,
        name: _nameController.text.trim(),
        icon: _selectedIcon,
      );

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }
}
