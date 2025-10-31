import 'dart:io';
import 'package:epubx/epubx.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_epub_reader/data/models/book.dart';
import 'dart:typed_data';

class EpubService {
  /// Импорт EPUB файла с устройства
  Future<Book?> importEpubFromFile(String filePath) async {
    try {
      final file = File(filePath);

      if (!await file.exists()) {
        throw Exception('File not found');
      }

      // Читаем EPUB
      final bytes = await file.readAsBytes();
      final epubBook = await EpubReader.readBook(bytes);

      // Получаем метаданные
      final title = epubBook.Title ?? 'Unknown Title';
      final author = epubBook.Author ?? 'Unknown Author';

      // Создаём директорию для хранения книг
      final appDir = await getApplicationDocumentsDirectory();
      final booksDir = Directory('${appDir.path}/books');
      if (!await booksDir.exists()) {
        await booksDir.create(recursive: true);
      }

      // Копируем файл в наше хранилище
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.epub';
      final newFilePath = '${booksDir.path}/$fileName';
      await file.copy(newFilePath);

      // Извлекаем и сохраняем обложку
      String? coverPath;
      try {
        final coverImage = epubBook.CoverImage;
        if (coverImage != null) {
          final coverFileName =
              '${DateTime.now().millisecondsSinceEpoch}_cover.png';
          final coverFile = File('${booksDir.path}/$coverFileName');

          // Конвертируем Image в bytes
          final imageBytes = coverImage.data; // ← Уже Uint8List!
          await coverFile.writeAsBytes(imageBytes);
          coverPath = coverFile.path;
        }
      } catch (e) {
        print('Failed to extract cover: $e');
      }

      // Создаём объект Book
      final book = Book()
        ..title = title
        ..author = author
        ..filePath = newFilePath
        ..coverPath = coverPath
        ..addedDate = DateTime.now()
        ..progress = 0.0
        ..lastReadMode = 'classic';

      return book;
    } catch (e) {
      print('Error importing EPUB: $e');
      return null;
    }
  }

  /// Открыть EPUB книгу для чтения
  Future<EpubBook?> openBook(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return null;
      }

      final bytes = await file.readAsBytes();
      return await EpubReader.readBook(bytes);
    } catch (e) {
      print('Error opening book: $e');
      return null;
    }
  }

  /// Получить список глав книги
  List<EpubChapter> getChapters(EpubBook book) {
    return book.Chapters ?? [];
  }

  /// Получить текст главы
  String? getChapterText(EpubChapter chapter) {
    return chapter.HtmlContent;
  }

  /// Получить все главы рекурсивно (включая подглавы)
  List<EpubChapter> getAllChaptersFlat(EpubBook book) {
    final chapters = <EpubChapter>[];

    void addChaptersRecursively(List<EpubChapter>? chapterList) {
      if (chapterList == null) return;

      for (var chapter in chapterList) {
        chapters.add(chapter);
        addChaptersRecursively(chapter.SubChapters);
      }
    }

    addChaptersRecursively(book.Chapters);
    return chapters;
  }

  /// Получить весь текст книги для RSVP режима
  Future<String> getAllBookText(EpubBook book) async {
    final chapters = getAllChaptersFlat(book);
    final buffer = StringBuffer();

    for (var chapter in chapters) {
      final content = chapter.HtmlContent;
      if (content != null) {
        buffer.writeln(content);
      }
    }

    return buffer.toString();
  }
}
