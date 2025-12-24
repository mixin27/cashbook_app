// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';

// import '../../../core/router/app_router.dart';
// import '../../../data/models/book_model.dart';
// import '../../../data/repositories/books_repository.dart';

// class BookShell extends StatefulWidget {
//   final String bookId;
//   final String bookName;
//   final Widget child;

//   const BookShell({
//     super.key,
//     required this.bookId,
//     required this.bookName,
//     required this.child,
//   });

//   @override
//   State<BookShell> createState() => _BookShellState();
// }

// class _BookShellState extends State<BookShell> {
//   int _selectedIndex = 0;

//   void _onItemTapped(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });

//     switch (index) {
//       case 0:
//         context.go('/book/${widget.bookId}?bookName=${widget.bookName}');
//         break;
//       case 1:
//         context.go('/book/${widget.bookId}/transactions');
//         break;
//       case 2:
//         context.go('/book/${widget.bookId}/categories');
//         break;
//       case 3:
//         context.go('/book/${widget.bookId}/payment-modes');
//         break;
//       case 4:
//         context.go('/book/${widget.bookId}/contacts');
//         break;
//       case 5:
//         context.go(
//           '/book/${widget.bookId}/reports?bookName=${widget.bookName}',
//         );
//         break;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final location = GoRouterState.of(context).uri.path;

//     // Determine selected index from route
//     if (location.contains('/transactions')) {
//       _selectedIndex = 1;
//     } else if (location.contains('/categories')) {
//       _selectedIndex = 2;
//     } else if (location.contains('/payment-modes')) {
//       _selectedIndex = 3;
//     } else if (location.contains('/contacts')) {
//       _selectedIndex = 4;
//     } else if (location.contains('/reports')) {
//       _selectedIndex = 5;
//     } else {
//       _selectedIndex = 0;
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: FutureBuilder<BookModel?>(
//           future: context.read<BooksRepository>().getBookById(widget.bookId),
//           builder: (context, snapshot) {
//             if (snapshot.hasData && snapshot.data != null) {
//               return Text(snapshot.data!.name);
//             }
//             return const Text('CashBook');
//           },
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.search),
//             onPressed: () {
//               context.push(
//                 '/book/${widget.bookId}/search',
//               ); // Navigate to search
//             },
//           ),
//           IconButton(
//             icon: const Icon(Icons.more_vert),
//             onPressed: () {
//               _showBookMenu(context);
//             },
//           ),
//         ],
//       ),
//       body: widget.child,
//       bottomNavigationBar: NavigationBar(
//         selectedIndex: _selectedIndex,
//         onDestinationSelected: _onItemTapped,
//         destinations: const [
//           NavigationDestination(
//             icon: Icon(Icons.dashboard_outlined),
//             selectedIcon: Icon(Icons.dashboard),
//             label: 'Overview',
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.receipt_long_outlined),
//             selectedIcon: Icon(Icons.receipt_long),
//             label: 'Transactions',
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.category_outlined),
//             selectedIcon: Icon(Icons.category),
//             label: 'Categories',
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.payment_outlined),
//             selectedIcon: Icon(Icons.payment),
//             label: 'Payment',
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.contacts_outlined),
//             selectedIcon: Icon(Icons.contacts),
//             label: 'Contacts',
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.assessment_outlined),
//             selectedIcon: Icon(Icons.assessment),
//             label: 'Reports',
//           ),
//         ],
//       ),
//     );
//   }

//   void _showBookMenu(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) => SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ListTile(
//               leading: const Icon(Icons.edit),
//               title: const Text('Edit Book'),
//               onTap: () {
//                 Navigator.pop(context);
//                 context.go(
//                   '/book/${widget.bookId}/edit?bookName=${widget.bookName}',
//                 );
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.archive),
//               title: const Text('Archive Book'),
//               onTap: () async {
//                 Navigator.pop(context);
//                 await context.read<BooksRepository>().archiveBook(
//                   widget.bookId,
//                 );
//                 if (context.mounted) {
//                   context.goToBooks();
//                 }
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.settings),
//               title: const Text('Book Settings'),
//               onTap: () {
//                 Navigator.pop(context);
//                 // todo(mixin27): Navigate to book settings
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
