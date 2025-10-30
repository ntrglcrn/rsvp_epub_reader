import 'package:hive/hive.dart';

part 'book.g.dart';

@HiveType(typeId: 0)
class Book extends HiveObject {
  @HiveField(0)
  late String title;

  @HiveField(1)
  String? author;

  @HiveField(2)
  String? coverPath;

  @HiveField(3)
  late String filePath;

  @HiveField(4)
  DateTime? addedDate;

  @HiveField(5)
  DateTime? lastRead;

  @HiveField(6)
  double progress = 0.0; // 0.0 - 1.0

  @HiveField(7)
  int lastWordIndex = 0;

  @HiveField(8)
  String? lastChapterId;

  @HiveField(9)
  String? lastCFI;

  @HiveField(10)
  String lastReadMode = 'classic'; // 'classic' or 'rsvp'

  Book();
}

@HiveType(typeId: 1)
class Bookmark extends HiveObject {
  @HiveField(0)
  late int bookId;

  @HiveField(1)
  String? chapterId;

  @HiveField(2)
  String? cfi;

  @HiveField(3)
  int? wordIndex;

  @HiveField(4)
  String? text;

  @HiveField(5)
  String? note;

  @HiveField(6)
  late DateTime createdAt;

  Bookmark();
}

@HiveType(typeId: 2)
class AppSettings extends HiveObject {
  @HiveField(0)
  bool isDarkMode = false;

  @HiveField(1)
  double fontSize = 16.0;

  @HiveField(2)
  double lineHeight = 1.5;

  @HiveField(3)
  String fontFamily = 'System';

  @HiveField(4)
  String backgroundColor = '#FFFFFF';

  @HiveField(5)
  String textColor = '#000000';

  @HiveField(6)
  int rsvpWordsPerMinute = 250;

  @HiveField(7)
  int rsvpWordsPerDisplay = 1;

  @HiveField(8)
  int rsvpRewindWords = 10;

  @HiveField(9)
  bool rsvpGroupShortWords = true;

  AppSettings();
}
