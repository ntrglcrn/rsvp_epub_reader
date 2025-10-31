import 'package:flutter/material.dart';
import 'package:flutter_epub_reader/data/models/book.dart';
import 'package:flutter_epub_reader/presentation/screens/reader/classic_reader_screen.dart';
import 'dart:io';

class BookCard extends StatelessWidget {
  final Book book;

  const BookCard({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: () {
          // Открываем ридер
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ClassicReaderScreen(book: book),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Cover
            Expanded(
              flex: 3,
              child: _buildCover(),
            ),

            // Progress indicator
            if (book.progress > 0)
              LinearProgressIndicator(
                value: book.progress,
                backgroundColor: Colors.grey[300],
              ),

            // Book Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (book.author != null)
                      Text(
                        book.author!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const Spacer(),
                    if (book.progress > 0)
                      Text(
                        '${(book.progress * 100).toInt()}% read',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCover() {
    if (book.coverPath != null && File(book.coverPath!).existsSync()) {
      return Image.file(
        File(book.coverPath!),
        fit: BoxFit.cover,
        width: double.infinity,
      );
    }

    // Default cover with book icon
    return Container(
      color: Colors.grey[300],
      child: Center(
        child: Icon(
          Icons.book,
          size: 64,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}
