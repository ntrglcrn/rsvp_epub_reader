import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'package:flutter_epub_reader/data/models/book.dart';
import 'package:flutter_epub_reader/data/datasources/local/database/app_database.dart';
import 'package:flutter_epub_reader/services/file_import_service.dart';
import 'package:flutter_epub_reader/presentation/screens/home/widgets/book_card.dart';
import 'package:flutter_epub_reader/presentation/screens/reader/classic_reader_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final AppDatabase _db = AppDatabase(); // твой singleton-style класс
  final FileImportService _fileImportService = FileImportService();

  List<Book> _books = [];
  int _selectedIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);
    try {
      final books = await _db.getAllBooks();
      setState(() => _books = books);
    } catch (e, st) {
      // Для отладки — можно логировать
      // ignore: avoid_print
      print('Error loading books: $e\n$st');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _importBookFromDevice() async {
    // Показать простой диалог загрузки
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final book = await _fileImportService.pickAndImportEpub();

      // Если пользователь отменил выбор или импорт не удался
      if (book == null) {
        if (mounted) {
          Navigator.of(context).pop(); // закрыть индикатор
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Импорт отменён или неудачен')),
          );
        }
        return;
      }

      // Сохраняем в базу (у тебя insertBook возвращает int index)
      await _db.insertBook(book);

      // Обновляем список
      await _loadBooks();

      if (mounted) {
        Navigator.of(context).pop(); // закрыть индикатор
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Книга "${book.title}" добавлена')),
        );
      }
    } catch (e, st) {
      if (mounted) Navigator.of(context).pop();
      // ignore: avoid_print
      print('Import error: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка при импорте: $e')),
        );
      }
    }
  }

  void _showAddBookDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить книгу'),
        content: const Text('Выберите источник книги'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _importBookFromDevice();
            },
            child: const Text('Импорт из файлов'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
        ],
      ),
    );
  }

  void _onItemTapped(int idx) {
    setState(() => _selectedIndex = idx);
  }

  Widget _buildLibraryView() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_books.isEmpty) {
      return const Center(child: Text('В библиотеке пока нет книг'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _books.length,
      itemBuilder: (context, index) {
        final book = _books[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ClassicReaderScreen(book: book),
              ),
            );
          },
          child: BookCard(book: book),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildLibraryView(),
      const Center(child: Text('Explore / Store (в разработке)')),
      const Center(child: Text('Settings (в разработке)')),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('My Library')),
      body: pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _showAddBookDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Book'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'Library',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
