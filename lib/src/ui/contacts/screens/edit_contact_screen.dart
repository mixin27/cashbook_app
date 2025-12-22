import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/contacts/models/contact_model.dart';
import '../../../data/contacts/repositories/contacts_repository.dart';
import '../../../utils/result.dart';
import '../../../utils/result.dart' as res;
import '../view_models/edit_contact_view_model.dart';

class EditContactScreen extends StatelessWidget {
  final String bookId;
  final String? contactId;

  const EditContactScreen({super.key, required this.bookId, this.contactId});

  @override
  Widget build(BuildContext context) {
    // If contactId is null, we are adding. No need to load contact first.
    if (contactId == null) {
      return ChangeNotifierProvider(
        create: (context) => EditContactViewModel(
          repository: context.read<ContactsRepository>(),
          bookId: bookId,
          contactId: null,
        ),
        child: const _EditContactScreenContent(isEditing: false),
      );
    }

    // If editing, load contact to ensure it exists and populate VM.
    return FutureBuilder<Result<ContactModel?>>(
      future: context.read<ContactsRepository>().getContactById(contactId!),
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

        // Pattern matching for Result
        return switch (result) {
          Ok<ContactModel?>(value: final contact) =>
            contact != null
                ? ChangeNotifierProvider(
                    create: (context) => EditContactViewModel(
                      repository: context.read<ContactsRepository>(),
                      bookId: bookId,
                      contactId: contactId,
                    )..loadContactCommand.execute(),
                    child: const _EditContactScreenContent(isEditing: true),
                  )
                : const Scaffold(
                    body: Center(child: Text('Contact not found')),
                  ),
          Error<ContactModel?>() => Scaffold(
            body: Center(child: Text('Error: ${result.error}')),
          ),
        };
      },
    );
  }
}

class _EditContactScreenContent extends StatefulWidget {
  final bool isEditing;
  const _EditContactScreenContent({required this.isEditing});

  @override
  State<_EditContactScreenContent> createState() =>
      _EditContactScreenContentState();
}

class _EditContactScreenContentState extends State<_EditContactScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  bool _initialLoad = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EditContactViewModel>();

    // Sync VM data to controllers once loaded (only for edit mode)
    if (widget.isEditing &&
        _initialLoad &&
        !viewModel.loadContactCommand.running &&
        !viewModel.loadContactCommand.error) {
      if (viewModel.name.isNotEmpty) _nameController.text = viewModel.name;
      if (viewModel.phone != null) _phoneController.text = viewModel.phone!;
      if (viewModel.email != null) _emailController.text = viewModel.email!;
      if (viewModel.address != null) {
        _addressController.text = viewModel.address!;
      }
      _initialLoad = false;
    }

    // Error handling for save
    if (viewModel.saveContactCommand.error) {
      final result = viewModel.saveContactCommand.result;
      // Cast to Error to access error property
      final errorInfo = result is Error ? result.error : 'Unknown error';

      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $errorInfo')));
        viewModel.saveContactCommand.clearResult();
      });
    }

    if (viewModel.saveContactCommand.completed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Only pop if we are still mounted
        if (mounted) {
          context.pop();
          viewModel.saveContactCommand.clearResult();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Contact' : 'Add Contact'),
      ),
      body: viewModel.loadContactCommand.running
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    onChanged: viewModel.setName,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    onChanged: viewModel.setPhone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    onChanged: viewModel.setEmail,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final emailRegex = RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}',
                        );
                        if (!emailRegex.hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    maxLines: 3,
                    onChanged: viewModel.setAddress,
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: viewModel.saveContactCommand.running
                        ? null
                        : () async {
                            if (_formKey.currentState!.validate()) {
                              await viewModel.saveContactCommand.execute();

                              if (!context.mounted) return;

                              if (viewModel.saveContactCommand.completed) {
                                Navigator.pop(context, true);
                              } else if (viewModel.saveContactCommand.result
                                  case res.Error(error: final error)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to save: $error'),
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.error,
                                  ),
                                );
                              }
                            }
                          },
                    child: viewModel.saveContactCommand.running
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
