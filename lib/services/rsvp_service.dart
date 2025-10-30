class RSVPService {
  /// Парсинг HTML текста на слова
  List<String> parseTextToWords(String htmlContent) {
    // Убираем HTML теги
    final cleanText = htmlContent.replaceAll(RegExp(r'<[^>]*>'), ' ');

    // Убираем лишние пробелы и переносы строк
    final normalizedText = cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();

    // Разбиваем на слова
    final words = normalizedText
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();

    return words;
  }

  /// Определение позиции ORP (Optimal Recognition Point) в слове
  /// ORP - оптимальная точка распознавания, обычно чуть левее центра
  int getORPPosition(String word) {
    final length = word.length;

    if (length <= 1) return 0;
    if (length <= 5) return 1;
    if (length <= 9) return 2;
    if (length <= 13) return 3;
    return 4;
  }

  /// Группировка коротких слов для улучшения читаемости
  List<String> groupShortWords(
    List<String> words, {
    int maxLength = 3,
    bool enabled = true,
  }) {
    if (!enabled) return words;

    final grouped = <String>[];
    String? buffer;

    for (var word in words) {
      if (word.length <= maxLength && buffer != null && buffer.length < 15) {
        buffer += ' $word';
      } else {
        if (buffer != null) {
          grouped.add(buffer);
        }
        buffer = word;
      }
    }

    if (buffer != null) {
      grouped.add(buffer);
    }

    return grouped;
  }

  /// Расчёт задержки для слова на основе пунктуации и WPM
  Duration getDelayForWord(String word, int wordsPerMinute) {
    final baseDuration = Duration(
      milliseconds: (60000 / wordsPerMinute).round(),
    );

    // Увеличиваем задержку для знаков препинания
    if (word.endsWith('.') || word.endsWith('!') || word.endsWith('?')) {
      return baseDuration * 2;
    }

    if (word.endsWith(',') || word.endsWith(';') || word.endsWith(':')) {
      return baseDuration * 1.5;
    }

    // Длинные слова читаются медленнее
    if (word.length > 10) {
      return baseDuration * 1.2;
    }

    return baseDuration;
  }

  /// Извлечение чистого текста из главы EPUB
  String extractTextFromChapter(String chapterContent) {
    // Базовая очистка HTML
    var text = chapterContent
        .replaceAll(RegExp(r'<script[^>]*>.*?</script>', dotAll: true), '')
        .replaceAll(RegExp(r'<style[^>]*>.*?</style>', dotAll: true), '')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');

    // Нормализация пробелов
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();

    return text;
  }

  /// Разбивка слова на части для отображения с выделением ORP
  WordParts splitWordByORP(String word) {
    final orpIndex = getORPPosition(word);

    return WordParts(
      before: word.substring(0, orpIndex),
      orp: word[orpIndex],
      after: orpIndex + 1 < word.length ? word.substring(orpIndex + 1) : '',
    );
  }
}

/// Части слова для отображения
class WordParts {
  final String before;
  final String orp;
  final String after;

  WordParts({required this.before, required this.orp, required this.after});

  String get fullWord => before + orp + after;
}
