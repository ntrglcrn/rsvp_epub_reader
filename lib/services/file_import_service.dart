import 'package:file_picker/file_picker.dart';
import 'package:flutter_epub_reader/services/epub_service.dart';
import 'package:flutter_epub_reader/data/models/book.dart';

class FileImportService {
  final EpubService _epubService = EpubService();

  /// Выбрать и импортировать EPUB файл
  Future<Book?> pickAndImportEpub() async {
    try {
      // Открываем file picker для выбора EPUB файла
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['epub'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return null; // Пользователь отменил выбор
      }

      final file = result.files.first;

      if (file.path == null) {
        throw Exception('File path is null');
      }

      // Импортируем EPUB файл
      final book = await _epubService.importEpubFromFile(file.path!);

      return book;
    } catch (e) {
      print('Error picking and importing EPUB: $e');
      rethrow;
    }
  }

  /// Проверка, является ли файл EPUB
  bool isEpubFile(String fileName) {
    return fileName.toLowerCase().endsWith('.epub');
  }
}
