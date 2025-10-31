import 'dart:io';
import 'package:epubx/epubx.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/models/book.dart';

class ClassicReaderScreen extends StatefulWidget {
  final Book book;

  const ClassicReaderScreen({super.key, required this.book});

  @override
  State<ClassicReaderScreen> createState() => _ClassicReaderScreenState();
}

class _ClassicReaderScreenState extends State<ClassicReaderScreen> {
  List<String> _pages = [];
  int _currentPage = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookContent();
    SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersive); // скрываем статус-бар
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.edgeToEdge); // возвращаем бар
    super.dispose();
  }

  Future<void> _loadBookContent() async {
    try {
      final bytes = await File(widget.book.filePath).readAsBytes();
      final epubBook = await EpubReader.readBook(bytes);

      // Собираем текст всех глав
      final buffer = StringBuffer();
      for (final chapter in epubBook.Chapters ?? []) {
        buffer.writeln(chapter.Title ?? '');
        final text = chapter.HtmlContent?.replaceAll(
                RegExp(r'<[^>]+>'), ' ') // убираем HTML теги
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        if (text != null) buffer.writeln(text);
      }

      final fullText = buffer.toString();
      _splitTextToPages(fullText);

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Ошибка при загрузке EPUB: $e');
      setState(() => _isLoading = false);
    }
  }

  void _splitTextToPages(String text) {
    const int charsPerPage = 1200; // можно подстроить под экран
    _pages = [];

    for (int i = 0; i < text.length; i += charsPerPage) {
      final end =
          (i + charsPerPage < text.length) ? i + charsPerPage : text.length;
      _pages.add(text.substring(i, end));
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      setState(() => _currentPage++);
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      setState(() => _currentPage--);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          middle: Text("Загрузка..."),
        ),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    if (_pages.isEmpty) {
      return const CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          middle: Text("Ошибка"),
        ),
        child: Center(child: Text("Не удалось загрузить содержимое книги")),
      );
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(widget.book.title),
      ),
      child: GestureDetector(
        onTapUp: (details) {
          final width = MediaQuery.of(context).size.width;
          if (details.localPosition.dx < width * 0.4) {
            _previousPage();
          } else if (details.localPosition.dx > width * 0.6) {
            _nextPage();
          }
        },
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity! < 0) {
            _nextPage(); // свайп влево → вперёд
          } else if (details.primaryVelocity! > 0) {
            _previousPage(); // свайп вправо → назад
          }
        },
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(
              _pages[_currentPage],
              style: const TextStyle(fontSize: 18, height: 1.5),
              textAlign: TextAlign.justify,
            ),
          ),
        ),
      ),
    );
  }
}
