import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart'; // <--- TAMBAHKAN IMPORT INI
import '../models/journal_entry.dart';

class EditNotePage extends StatefulWidget {
  final JournalEntry entry;

  const EditNotePage({super.key, required this.entry});

  @override
  State<EditNotePage> createState() => _EditNotePageState();
}

class _EditNotePageState extends State<EditNotePage> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  DateTime? _selectedDateTime;
  File? _imageFile;

  // --- FUNGSI LOGIKA ANDA TETAP SAMA ---

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry.title);
    _descController = TextEditingController(text: widget.entry.description);
    _selectedDateTime = widget.entry.dateTime;
    _imageFile =
        widget.entry.imagePath.isNotEmpty ? File(widget.entry.imagePath) : null;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(
          _selectedDateTime ?? DateTime.now(),
        ),
      );
      if (time != null) {
        setState(() {
          _selectedDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  void _saveChanges() {
    if (_titleController.text.isEmpty ||
        _descController.text.isEmpty ||
        _selectedDateTime == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lengkapi semua data')));
      return;
    }

    final updated = JournalEntry(
      title: _titleController.text,
      description: _descController.text,
      imagePath: _imageFile?.path ?? '',
      dateTime: _selectedDateTime!,
    );

    // Kirim data yang sudah diupdate kembali ke halaman sebelumnya
    Navigator.pop(context, updated);
  }

  // <--- WIDGET BANTUAN UNTUK PREVIEW GAMBAR (SAMA SEPERTI ADDNOTE) ---
  Widget _buildImagePreview() {
    final borderColor =
        Theme.of(context).colorScheme.onBackground.withOpacity(0.4);

    if (_imageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          _imageFile!,
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    } else {
      return Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 50,
          color: borderColor,
        ),
      );
    }
  }

  // --- PERUBAHAN BESAR ADA DI FUNGSI build ---
  @override
  Widget build(BuildContext context) {
    // Dapatkan warna tombol dari tema
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimaryColor = Theme.of(context).colorScheme.onPrimary;

    return Scaffold(
      // AppBar tetap ada
      appBar: AppBar(title: const Text('Edit Jurnal')),
      body: SingleChildScrollView(
        // Beri padding di luar Card
        padding: const EdgeInsets.all(16),
        child: Card(
          // Kita pakai warna card dari tema (gelap/cerah)
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            // Beri padding di dalam Card
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. TextField Judul
                TextField(
                  controller: _titleController,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Judul Kegiatan',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 16),

                // 2. TextField Deskripsi
                TextField(
                  controller: _descController,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                ),
                const SizedBox(height: 20),

                // 3. Image Preview
                _buildImagePreview(),
                const SizedBox(height: 16),

                // 4. Tampilkan Waktu yang Dipilih
                Center(
                  child: Text(
                    _selectedDateTime == null
                        ? 'Waktu belum diatur'
                        // Format tanggal agar lebih rapi
                        : DateFormat('dd MMMM yyyy, HH:mm')
                            .format(_selectedDateTime!),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onBackground
                              .withOpacity(0.7),
                        ),
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Tombol Pilih Waktu & Foto
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickDateTime,
                      icon: const Icon(Icons.calendar_today_outlined),
                      // Gunakan label "Ubah"
                      label: const Text('Ubah Waktu'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library_outlined),
                      // Gunakan label "Ganti"
                      label: const Text('Ganti Foto'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // 6. Tombol Simpan
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveChanges, // Panggil fungsi save
                    icon: Icon(Icons.save, color: onPrimaryColor),
                    label: Text(
                      'Simpan Perubahan', // Label "Simpan Perubahan"
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: onPrimaryColor),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
