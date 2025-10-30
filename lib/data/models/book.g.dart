// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BookAdapter extends TypeAdapter<Book> {
  @override
  final int typeId = 0;

  @override
  Book read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Book()
      ..title = fields[0] as String
      ..author = fields[1] as String?
      ..coverPath = fields[2] as String?
      ..filePath = fields[3] as String
      ..addedDate = fields[4] as DateTime?
      ..lastRead = fields[5] as DateTime?
      ..progress = fields[6] as double
      ..lastWordIndex = fields[7] as int
      ..lastChapterId = fields[8] as String?
      ..lastCFI = fields[9] as String?
      ..lastReadMode = fields[10] as String;
  }

  @override
  void write(BinaryWriter writer, Book obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.author)
      ..writeByte(2)
      ..write(obj.coverPath)
      ..writeByte(3)
      ..write(obj.filePath)
      ..writeByte(4)
      ..write(obj.addedDate)
      ..writeByte(5)
      ..write(obj.lastRead)
      ..writeByte(6)
      ..write(obj.progress)
      ..writeByte(7)
      ..write(obj.lastWordIndex)
      ..writeByte(8)
      ..write(obj.lastChapterId)
      ..writeByte(9)
      ..write(obj.lastCFI)
      ..writeByte(10)
      ..write(obj.lastReadMode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BookmarkAdapter extends TypeAdapter<Bookmark> {
  @override
  final int typeId = 1;

  @override
  Bookmark read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Bookmark()
      ..bookId = fields[0] as int
      ..chapterId = fields[1] as String?
      ..cfi = fields[2] as String?
      ..wordIndex = fields[3] as int?
      ..text = fields[4] as String?
      ..note = fields[5] as String?
      ..createdAt = fields[6] as DateTime;
  }

  @override
  void write(BinaryWriter writer, Bookmark obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.bookId)
      ..writeByte(1)
      ..write(obj.chapterId)
      ..writeByte(2)
      ..write(obj.cfi)
      ..writeByte(3)
      ..write(obj.wordIndex)
      ..writeByte(4)
      ..write(obj.text)
      ..writeByte(5)
      ..write(obj.note)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookmarkAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 2;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings()
      ..isDarkMode = fields[0] as bool
      ..fontSize = fields[1] as double
      ..lineHeight = fields[2] as double
      ..fontFamily = fields[3] as String
      ..backgroundColor = fields[4] as String
      ..textColor = fields[5] as String
      ..rsvpWordsPerMinute = fields[6] as int
      ..rsvpWordsPerDisplay = fields[7] as int
      ..rsvpRewindWords = fields[8] as int
      ..rsvpGroupShortWords = fields[9] as bool;
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.isDarkMode)
      ..writeByte(1)
      ..write(obj.fontSize)
      ..writeByte(2)
      ..write(obj.lineHeight)
      ..writeByte(3)
      ..write(obj.fontFamily)
      ..writeByte(4)
      ..write(obj.backgroundColor)
      ..writeByte(5)
      ..write(obj.textColor)
      ..writeByte(6)
      ..write(obj.rsvpWordsPerMinute)
      ..writeByte(7)
      ..write(obj.rsvpWordsPerDisplay)
      ..writeByte(8)
      ..write(obj.rsvpRewindWords)
      ..writeByte(9)
      ..write(obj.rsvpGroupShortWords);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
