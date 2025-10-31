import 'package:file_picker/file_picker.dart';
import 'package:flutter_epub_reader/data/models/book.dart';
import 'package:flutter_epub_reader/services/epub_service.dart';

class FileImportService {
  final EpubService _epubService = EpubService();

  /// Открывает диалог выбора EPUB и импортирует книгу
  Future<Book?> pickAndImportEpub() async {
    try {
      print('📁 Открытие выбора файла...');

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['epub'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        print('❌ Выбор файла отменён пользователем.');
        return null;
      }

      final file = result.files.first;
      final filePath = file.path;

      if (filePath == null) {
        throw Exception('Не удалось определить путь к файлу.');
      }

      print('📘 Импорт EPUB из: $filePath');

      // Импорт через EpubService
      final book = await _epubService.importEpubFromFile(filePath);

      if (book != null) {
        print('✅ Книга импортирована: ${book.title}');
      } else {
        print('⚠️ Не удалось импортировать книгу.');
      }

      return book;
    } catch (e, st) {
      print('❌ Ошибка при импорте EPUB: $e\n$st');
      return null;
    }
  }

  /// Проверяет, является ли файл EPUB
  bool isEpubFile(String fileName) {
    return fileName.toLowerCase().endsWith('.epub');
  }
}
