import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:personal_journal/pages/edit_note_page.dart';

class JournalDetailPage extends StatelessWidget {
  final JournalEntry entry;
  final int index; // Kita perlu index untuk memberi tahu HomePage
  final Function(int, JournalEntry) onEdit;
  final Function(int) onDelete;

  const JournalDetailPage({
    super.key,
    required this.entry,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  // Fungsi untuk navigasi ke halaman Edit
  void _navigateEdit(BuildContext context) async {
    // Pindah ke EditNotePage dan tunggu hasilnya (updated entry)
    final updatedEntry = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditNotePage(entry: entry),
      ),
    );

    // Jika ada hasil (tidak di-cancel), panggil fungsi onEdit
    if (updatedEntry != null) {
      onEdit(index, updatedEntry);
      // Tutup halaman detail setelah selesai edit
      Navigator.pop(context);
    }
  }

  // Fungsi untuk konfirmasi hapus
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              // Panggil fungsi onDelete dari HomePage
              onDelete(index);
              // Tutup dialog
              Navigator.of(context).pop();
              // Tutup halaman detail (kembali ke HomePage)
              Navigator.of(context).pop();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onPrimaryColor = theme.colorScheme.onPrimary;

    return Scaffold(
      appBar: AppBar(
        // Kita gunakan warna primary (Teal) untuk AppBar di halaman detail
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: onPrimaryColor, // Teks & ikon jadi gelap/cerah
        title: Text(
          'Detail Catatan',
          style: TextStyle(
            color: onPrimaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Tombol Hapus
          IconButton(
            icon: Icon(Icons.delete_outline, color: onPrimaryColor),
            tooltip: 'Hapus',
            onPressed: () => _confirmDelete(context),
          ),
          // Tombol Edit
          IconButton(
            icon: Icon(Icons.edit_outlined, color: onPrimaryColor),
            tooltip: 'Edit',
            onPressed: () => _navigateEdit(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Tampilkan Gambar (jika ada)
            if (entry.imagePath.isNotEmpty)
              Image.file(
                File(entry.imagePath),
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
              ),

            // 2. Konten Teks
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul
                  Text(
                    entry.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tanggal & Waktu
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: theme.colorScheme.onBackground.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('dd MMMM yyyy, HH:mm')
                            .format(entry.dateTime),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color:
                              theme.colorScheme.onBackground.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Divider
                  Divider(
                      color: theme.colorScheme.onBackground.withOpacity(0.2)),
                  const SizedBox(height: 20),

                  // Deskripsi
                  Text(
                    entry.description,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.5, // Jarak antar baris
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
