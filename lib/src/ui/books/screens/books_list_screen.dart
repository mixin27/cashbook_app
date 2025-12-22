import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/result.dart' as res;

import '../../../data/books/models/book_model.dart';
import '../../../routing/routes.dart';
import '../view_models/books_list_view_model.dart';
import '../widgets/book_card.dart';

class BooksListScreen extends StatelessWidget {
  final BooksListViewModel viewModel;

  const BooksListScreen({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Books'),
        actions: [
          ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              return IconButton(
                icon: Icon(
                  viewModel.showArchived
                      ? Icons.inventory_2
                      : Icons.inventory_2_outlined,
                ),
                tooltip: viewModel.showArchived
                    ? 'Hide Archived'
                    : 'Show Archived',
                onPressed: viewModel.toggleShowArchived,
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.booksStream == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return StreamBuilder<List<BookModel>>(
            stream: viewModel.booksStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading books',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              final books = snapshot.data ?? [];

              if (books.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.book_outlined,
                        size: 64,
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        viewModel.showArchived
                            ? 'No archived books'
                            : 'No books yet',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        viewModel.showArchived
                            ? 'Your archived books will appear here'
                            : 'Create your first book to get started',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      if (!viewModel.showArchived) ...[
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _navigateToCreateBook(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Create Book'),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index];
                  return BookCard(
                    book: book,
                    onTap: () => _navigateToBookDetail(context, book),
                    onArchive: book.isArchived
                        ? () => _unarchiveBook(context, book)
                        : () => _archiveBook(context, book),
                    onDelete: () => _deleteBook(context, book),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToCreateBook(context),
        icon: const Icon(Icons.add),
        label: const Text('New Book'),
      ),
    );
  }

  void _navigateToCreateBook(BuildContext context) {
    context.push(Routes.createBook);
  }

  void _navigateToBookDetail(BuildContext context, BookModel book) {
    context.push(Routes.bookById(book.id, book.name));
  }

  void _archiveBook(BuildContext context, BookModel book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive Book'),
        content: Text('Are you sure you want to archive "${book.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await viewModel.archiveBookCommand.execute(book.id);

      if (!context.mounted) return;

      if (viewModel.archiveBookCommand.completed) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${book.name} archived')));
      } else if (viewModel.archiveBookCommand.result case res.Error(
        error: final error,
      )) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to archive book: $error'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _unarchiveBook(BuildContext context, BookModel book) async {
    await viewModel.unarchiveBookCommand.execute(book.id);

    if (!context.mounted) return;

    if (viewModel.unarchiveBookCommand.completed) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${book.name} unarchived')));
    } else if (viewModel.unarchiveBookCommand.result case res.Error(
      error: final error,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to unarchive book: $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _deleteBook(BuildContext context, BookModel book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text(
          'Are you sure you want to delete "${book.name}"? This action cannot be undone and will delete all transactions, categories, and contacts associated with this book.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await viewModel.deleteBookCommand.execute(book.id);

      if (!context.mounted) return;

      if (viewModel.deleteBookCommand.completed) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${book.name} deleted')));
      } else if (viewModel.deleteBookCommand.result case res.Error(
        error: final error,
      )) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete book: $error'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
