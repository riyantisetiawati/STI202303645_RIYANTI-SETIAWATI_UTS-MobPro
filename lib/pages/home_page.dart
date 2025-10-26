import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
// import 'package:personal_journal/pages/edit_note_page.dart'; // <--- HAPUS IMPORT INI
import 'package:personal_journal/pages/journal_detail_page.dart'; // <--- TAMBAH IMPORT INI
import '../models/journal_entry.dart';
import 'package:intl/intl.dart';

class HomePage extends StatelessWidget {
  final List<JournalEntry> entries;
  final Function(int) onDelete;
  final Function(int, JournalEntry) onEdit;

  const HomePage({
    super.key,
    required this.entries,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Text(
          'Belum ada catatan.',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
      );
    }

    return MasonryGridView.count(
      padding: const EdgeInsets.all(10),
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final e = entries[index];

        final cardColor = Theme.of(context).colorScheme.primary;
        final textColor = Theme.of(context).colorScheme.onPrimary;
        final dateColor =
            Theme.of(context).colorScheme.onPrimary.withOpacity(0.7);

        // <--- PERUBAHAN 1: Bungkus Card dengan InkWell
        return InkWell(
          onTap: () {
            // Navigasi ke Halaman Detail
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => JournalDetailPage(
                  entry: e,
                  index: index,
                  onEdit: onEdit, // Teruskan fungsi
                  onDelete: onDelete, // Teruskan fungsi
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16), // Efek ripple
          child: Card(
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: cardColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (e.imagePath.isNotEmpty)
                  Image.file(
                    File(e.imagePath),
                    width: double.infinity,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // <--- PERUBAHAN 2: Hapus Row yang berisi PopupMenuButton
                      // Cukup tampilkan tanggal saja
                      Text(
                        DateFormat('dd MMM').format(e.dateTime),
                        style: TextStyle(
                          color: dateColor,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // --- Akhir Perubahan 2 ---

                      Text(
                        e.title,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      Text(
                        e.description,
                        style: TextStyle(
                          color: dateColor,
                          fontSize: 14,
                          height: 1.4,
                        ),
                        maxLines: 10,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
