import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:epubx/epubx.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_epub_reader/data/models/book.dart';

class EpubService {
  /// Импорт EPUB файла, извлечение метаданных и обложки
  Future<Book?> importEpubFromFile(String filePath) async {
    try {
      print('📘 Импорт EPUB из: $filePath');

      final file = File(filePath);
      if (!await file.exists()) {
        print('❌ Файл не найден');
        return null;
      }

      // Читаем файл полностью в память
      final Uint8List bytes = await file.readAsBytes();
      print('✅ Файл прочитан (${bytes.lengthInBytes} байт)');

      // Парсим EPUB (в изоляте, чтобы не блокировать UI)
      final EpubBook epubBook = await compute(_readEpubIsolate, bytes);
      print('✅ EPUB распознан: ${epubBook.Title}');

      // Создаём директорию хранения
      final appDir = await getApplicationDocumentsDirectory();
      final booksDir = Directory(p.join(appDir.path, 'books'));
      if (!await booksDir.exists()) {
        await booksDir.create(recursive: true);
      }

      // Копируем оригинальный файл
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.epub';
      final newFilePath = p.join(booksDir.path, fileName);
      await file.copy(newFilePath);

      // Извлекаем обложку (если есть)
      String? coverPath;
      try {
        final cover = epubBook.CoverImage;
        if (cover != null && cover.data.isNotEmpty) {
          final coverFile = File(p.join(
            booksDir.path,
            '${DateTime.now().millisecondsSinceEpoch}_cover.png',
          ));
          await coverFile.writeAsBytes(cover.data);
          coverPath = coverFile.path;
        }
      } catch (e) {
        print('⚠️ Ошибка при извлечении обложки: $e');
      }

      // Создаём модель
      final book = Book()
        ..title = epubBook.Title ?? 'Без названия'
        ..author = epubBook.Author ?? 'Неизвестный автор'
        ..filePath = newFilePath
        ..coverPath = coverPath
        ..addedDate = DateTime.now()
        ..progress = 0.0
        ..lastReadMode = 'classic';

      print('✅ Книга импортирована: ${book.title}');

      return book;
    } catch (e, st) {
      print('❌ Ошибка при разборе EPUB: $e');
      print(st);
      return null;
    }
  }

  /// Изолированный парсер EPUB (используется с compute)
  static Future<EpubBook> _readEpubIsolate(Uint8List bytes) async {
    return EpubReader.readBook(bytes);
  }

  /// Открыть сохранённую EPUB книгу
  Future<EpubBook?> openBook(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;

      final bytes = await file.readAsBytes();
      return await compute(_readEpubIsolate, bytes);
    } catch (e, st) {
      print('Ошибка при открытии книги: $e\n$st');
      return null;
    }
  }

  /// Получить главы
  List<EpubChapter> getChapters(EpubBook book) {
    return book.Chapters ?? [];
  }

  /// Текст конкретной главы
  String? getChapterText(EpubChapter chapter) {
    return chapter.HtmlContent;
  }

  /// Все главы (включая подглавы)
  List<EpubChapter> getAllChaptersFlat(EpubBook book) {
    final result = <EpubChapter>[];

    void traverse(List<EpubChapter>? chapters) {
      if (chapters == null) return;
      for (final ch in chapters) {
        result.add(ch);
        traverse(ch.SubChapters);
      }
    }

    traverse(book.Chapters);
    return result;
  }

  /// Объединённый текст книги
  Future<String> getAllBookText(EpubBook book) async {
    final buffer = StringBuffer();
    for (final chapter in getAllChaptersFlat(book)) {
      if (chapter.HtmlContent != null) buffer.writeln(chapter.HtmlContent);
    }
    return buffer.toString();
  }
}
