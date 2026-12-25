import 'package:flutter/material.dart';

import '../config.dart';
import '../models/book.dart';
import 'add_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Book> _books = [];

  int get _finishedCount => _books.where((book) => book.finished).length;

  Future<void> _openAddScreen() async {
    final addedBook = await Navigator.push<Book>(
      context,
      MaterialPageRoute(builder: (_) => const AddScreen()),
    );
    if (!mounted) return;
    if (addedBook != null) {
      setState(() {
        _books.add(addedBook);
      });
    }
  }

  Future<void> _openDetailScreen(Book book) async {
    final isDone = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(book: book)),
    );
    if (!mounted) return;
    if (isDone == true) {
      setState(() {
        book.finished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('บันทึกการอ่าน · $studentId'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'อ่านจบ $_finishedCount/${_books.length} เล่ม',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: _books.isEmpty
                ? const Center(
                    child: Text('ยังไม่มีหนังสือ กด + เพื่อเพิ่ม'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: _books.length,
                    itemBuilder: (context, index) {
                      final book = _books[index];
                      return InkWell(
                        onTap: () => _openDetailScreen(book),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Text('${book.pages}'),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  book.title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    decoration: book.finished
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    color: book.finished
                                        ? colorScheme.onSurfaceVariant
                                        : colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Icon(
                                book.finished
                                    ? Icons.check_circle
                                    : Icons.menu_book,
                                color: colorScheme.onSurface,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}
