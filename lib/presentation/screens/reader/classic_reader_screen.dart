import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_epub_reader/data/models/book.dart';
import 'package:flutter_epub_reader/services/epub_service.dart';
import 'package:epubx/epubx.dart';

class ClassicReaderScreen extends ConsumerStatefulWidget {
  final Book book;

  const ClassicReaderScreen({
    super.key,
    required this.book,
  });

  @override
  ConsumerState<ClassicReaderScreen> createState() =>
      _ClassicReaderScreenState();
}

class _ClassicReaderScreenState extends ConsumerState<ClassicReaderScreen> {
  final EpubService _epubService = EpubService();

  EpubBook? _epubBook;
  List<EpubChapter> _chapters = [];
  int _currentChapterIndex = 0;
  bool _isLoading = true;

  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _loadBook();
  }

  Future<void> _loadBook() async {
    try {
      final epubBook = await _epubService.openBook(widget.book.filePath);

      if (epubBook != null) {
        final chapters = _epubService.getAllChaptersFlat(epubBook);

        setState(() {
          _epubBook = epubBook;
          _chapters = chapters;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to load book'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading book: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.book.title),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_epubBook == null || _chapters.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.book.title),
        ),
        body: const Center(
          child: Text('Failed to load book'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: _showChapterList,
            tooltip: 'Table of Contents',
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Bookmark feature coming soon!'),
                ),
              );
            },
            tooltip: 'Add Bookmark',
          ),
          IconButton(
            icon: const Icon(Icons.speed),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('RSVP mode coming soon!'),
                ),
              );
            },
            tooltip: 'RSVP Mode',
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: _chapters.length,
        onPageChanged: (index) {
          setState(() {
            _currentChapterIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return _buildChapterPage(_chapters[index]);
        },
      ),
      bottomNavigationBar: _buildNavigationBar(),
    );
  }

  Widget _buildChapterPage(EpubChapter chapter) {
    final content = chapter.HtmlContent ?? '';

    // Простая очистка HTML тегов для отображения
    final cleanText = _cleanHtml(content);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chapter.Title != null && chapter.Title!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Text(
                chapter.Title!,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          Text(
            cleanText,
            style: const TextStyle(
              fontSize: 18,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  String _cleanHtml(String html) {
    // Базовая очистка HTML тегов
    var text = html
        .replaceAll(RegExp(r'<script[^>]*>.*?</script>', dotAll: true), '')
        .replaceAll(RegExp(r'<style[^>]*>.*?</style>', dotAll: true), '')
        .replaceAll(RegExp(r'<br\s*/?>'), '\n')
        .replaceAll(RegExp(r'<p[^>]*>'), '\n')
        .replaceAll(RegExp(r'</p>'), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');

    // Убираем лишние пробелы и переносы
    text = text.replaceAll(RegExp(r'\n\s*\n\s*\n+'), '\n\n').trim();

    return text;
  }

  Widget _buildNavigationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _currentChapterIndex > 0
                ? () {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                : null,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Chapter ${_currentChapterIndex + 1} of ${_chapters.length}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: (_currentChapterIndex + 1) / _chapters.length,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: _currentChapterIndex < _chapters.length - 1
                ? () {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }

  void _showChapterList() {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView.builder(
        itemCount: _chapters.length,
        itemBuilder: (context, index) {
          final chapter = _chapters[index];
          final isCurrentChapter = index == _currentChapterIndex;

          return ListTile(
            title: Text(
              chapter.Title ?? 'Chapter ${index + 1}',
              style: TextStyle(
                fontWeight:
                    isCurrentChapter ? FontWeight.bold : FontWeight.normal,
                color: isCurrentChapter
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
            leading: CircleAvatar(
              backgroundColor: isCurrentChapter
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey[300],
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: isCurrentChapter ? Colors.white : Colors.black,
                  fontSize: 12,
                ),
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
