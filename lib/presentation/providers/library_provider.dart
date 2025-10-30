import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_epub_reader/data/models/book.dart';
import 'package:flutter_epub_reader/data/datasources/local/database/app_database.dart';

// Provider для базы данных
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

// Provider для инициализации БД
final databaseInitProvider = FutureProvider<void>((ref) async {
  final database = ref.watch(databaseProvider);
  await database.init();
});

// Provider для списка книг
final booksProvider = FutureProvider<List<Book>>((ref) async {
  // Ждём инициализации БД
  await ref.watch(databaseInitProvider.future);

  final database = ref.watch(databaseProvider);
  return await database.getAllBooks();
});

// Provider для добавления книги
final addBookProvider = Provider<Future<void> Function(Book)>((ref) {
  return (Book book) async {
    final database = ref.read(databaseProvider);
    await database.insertBook(book);
    ref.invalidate(booksProvider);
  };
});

// Provider для удаления книги
final deleteBookProvider = Provider<Future<void> Function(int)>((ref) {
  return (int bookIndex) async {
    final database = ref.read(databaseProvider);
    await database.deleteBook(bookIndex);
    ref.invalidate(booksProvider);
  };
});

// Provider для обновления книги
final updateBookProvider = Provider<Future<void> Function(int, Book)>((ref) {
  return (int index, Book book) async {
    final database = ref.read(databaseProvider);
    await database.updateBook(index, book);
    ref.invalidate(booksProvider);
  };
});

// Provider для получения конкретной книги
final bookProvider = FutureProvider.family<Book?, int>((ref, bookIndex) async {
  await ref.watch(databaseInitProvider.future);

  final database = ref.watch(databaseProvider);
  return await database.getBook(bookIndex);
});
