import 'dart:io';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';

class GalleryPage extends StatelessWidget {
  final List<JournalEntry> entries;

  const GalleryPage({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    final images = entries.where((e) => e.imagePath.isNotEmpty).toList();

    if (images.isEmpty) {
      return const Center(child: Text('Belum ada foto tersimpan.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.file(File(images[index].imagePath), fit: BoxFit.cover),
            Container(
              alignment: Alignment.bottomCenter,
              color: Colors.black54,
              child: Text(
                images[index].title,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        );
      },
    );
  }
}
