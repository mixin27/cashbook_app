import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/contacts/models/contact_model.dart';
import '../../../data/contacts/repositories/contacts_repository.dart';
import '../view_models/contacts_list_view_model.dart';

class ContactsListScreen extends StatelessWidget {
  final String bookId;

  const ContactsListScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ContactsListViewModel(
        repository: context.read<ContactsRepository>(),
        bookId: bookId,
      ),
      child: const _ContactsListView(),
    );
  }
}

class _ContactsListView extends StatefulWidget {
  const _ContactsListView();

  @override
  State<_ContactsListView> createState() => _ContactsListViewState();
}

class _ContactsListViewState extends State<_ContactsListView> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ContactsListViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search contacts...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _isSearching
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          viewModel.clearSearch();
                          setState(() {
                            _isSearching = false;
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                if (value.isEmpty) {
                  viewModel.clearSearch();
                  setState(() {
                    _isSearching = false;
                  });
                } else {
                  viewModel.searchContactsCommand.execute(value);
                  setState(() {
                    _isSearching = true;
                  });
                }
              },
            ),
          ),

          // Contact list
          Expanded(
            child: _isSearching
                ? _buildSearchResults(viewModel)
                : _buildContactsList(viewModel),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/books/${viewModel.bookId}/contacts/add');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchResults(ContactsListViewModel viewModel) {
    if (viewModel.searchContactsCommand.running) {
      return const Center(child: CircularProgressIndicator());
    }

    final results = viewModel.searchResults;

    if (results.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No contacts found'),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (context, index) {
        return _buildContactCard(context, results[index]);
      },
    );
  }

  Widget _buildContactsList(ContactsListViewModel viewModel) {
    return StreamBuilder<List<ContactModel>>(
      stream: viewModel.watchContacts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final contacts = snapshot.data ?? [];

        if (contacts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.contacts_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No contacts yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text('Tap + to add a contact'),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: contacts.length,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemBuilder: (context, index) {
            return _buildContactCard(context, contacts[index]);
          },
        );
      },
    );
  }

  Widget _buildContactCard(BuildContext context, ContactModel contact) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            contact.name.substring(0, 1).toUpperCase(),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(contact.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (contact.phone != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.phone, size: 14),
                  const SizedBox(width: 4),
                  Text(contact.phone!),
                ],
              ),
            ],
            if (contact.email != null) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.email, size: 14),
                  const SizedBox(width: 4),
                  Expanded(child: Text(contact.email!)),
                ],
              ),
            ],
          ],
        ),
        onTap: () {
          context.push('/books/${contact.bookId}/contacts/${contact.id}');
        },
      ),
    );
  }
}
