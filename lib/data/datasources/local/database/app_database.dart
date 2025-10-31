import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_epub_reader/data/models/book.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  static const String _booksBox = 'books';
  static const String _bookmarksBox = 'bookmarks';
  static const String _settingsBox = 'settings';

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();

    // Безопасная регистрация адаптеров
    if (!Hive.isAdapterRegistered(BookAdapter().typeId)) {
      Hive.registerAdapter(BookAdapter());
    }
    if (!Hive.isAdapterRegistered(BookmarkAdapter().typeId)) {
      Hive.registerAdapter(BookmarkAdapter());
    }
    if (!Hive.isAdapterRegistered(AppSettingsAdapter().typeId)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }

    // Открываем boxes, только если не открыты
    if (!Hive.isBoxOpen(_booksBox)) {
      await Hive.openBox<Book>(_booksBox);
    }
    if (!Hive.isBoxOpen(_bookmarksBox)) {
      await Hive.openBox<Bookmark>(_bookmarksBox);
    }
    if (!Hive.isBoxOpen(_settingsBox)) {
      await Hive.openBox<AppSettings>(_settingsBox);
    }

    _initialized = true;
  }

  // Book operations
  Future<int> insertBook(Book book) async {
    await init();
    final box = Hive.box<Book>(_booksBox);
    return await box.add(book);
  }

  Future<List<Book>> getAllBooks() async {
    await init();
    final box = Hive.box<Book>(_booksBox);
    return box.values.toList();
  }

  Future<Book?> getBook(int index) async {
    await init();
    final box = Hive.box<Book>(_booksBox);
    return box.getAt(index);
  }

  Future<void> updateBook(int index, Book book) async {
    await init();
    final box = Hive.box<Book>(_booksBox);
    await box.putAt(index, book);
  }

  Future<void> deleteBook(int index) async {
    await init();
    final box = Hive.box<Book>(_booksBox);
    await box.deleteAt(index);
  }

  // Bookmark operations
  Future<int> insertBookmark(Bookmark bookmark) async {
    await init();
    final box = Hive.box<Bookmark>(_bookmarksBox);
    return await box.add(bookmark);
  }

  Future<List<Bookmark>> getBookmarksForBook(int bookId) async {
    await init();
    final box = Hive.box<Bookmark>(_bookmarksBox);
    return box.values.where((b) => b.bookId == bookId).toList();
  }

  Future<void> deleteBookmark(int index) async {
    await init();
    final box = Hive.box<Bookmark>(_bookmarksBox);
    await box.deleteAt(index);
  }

  // Settings operations
  Future<AppSettings> getSettings() async {
    await init();
    final box = Hive.box<AppSettings>(_settingsBox);

    if (box.isEmpty) {
      final settings = AppSettings();
      await box.add(settings);
      return settings;
    }

    return box.getAt(0)!;
  }

  Future<void> updateSettings(AppSettings settings) async {
    await init();
    final box = Hive.box<AppSettings>(_settingsBox);

    if (box.isEmpty) {
      await box.add(settings);
    } else {
      await box.putAt(0, settings);
    }
  }

  Future<void> close() async {
    await Hive.close();
  }
}
