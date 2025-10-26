import 'package:flutter/material.dart';
import 'package:personal_journal/services/storage_service.dart';
import 'pages/home_page.dart';
import 'pages/add_note_page.dart';
import 'pages/gallery_page.dart';
import 'models/journal_entry.dart';

void main() {
  runApp(const PersonalJournalApp());
}

class PersonalJournalApp extends StatefulWidget {
  const PersonalJournalApp({super.key});

  @override
  State<PersonalJournalApp> createState() => _PersonalJournalAppState();
}

class _PersonalJournalAppState extends State<PersonalJournalApp> {
  List<JournalEntry> entries = [];
  int _selectedIndex = 0;

  ThemeMode _themeMode = ThemeMode.dark;

  final List<String> _pageTitles = [
    'Personal Journal',
    'Tambah Jurnal',
    'Galeri',
  ];

  final List<IconData> _pageIcons = [
    Icons.home,
    Icons.add_circle,
    Icons.photo,
  ];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final data = await StorageService.loadEntries();
    setState(() => entries = data);
  }

  void _addEntry(JournalEntry entry) {
    setState(() {
      entries.add(entry);
    });
    StorageService.saveEntries(entries);
  }

  void _editEntry(int index, JournalEntry updatedEntry) {
    setState(() {
      entries[index] = updatedEntry;
    });
    StorageService.saveEntries(entries);
  }

  void _deleteEntry(int index) {
    setState(() {
      entries.removeAt(index);
    });
    StorageService.saveEntries(entries);
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  // <--- PERBAIKAN 1: "Tentang Aplikasi"
  // Fungsi ini sekarang membutuhkan BuildContext sebagai parameter
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context, // Gunakan context yang dikirim
      builder: (dialogContext) => AlertDialog(
        // Ganti nama agar tidak bingung
        title: const Text('Tentang Aplikasi'),
        content: const Text(
            'Personal Journal v1.0.0\nDibuat Untuk Memenuhi Tugas UTS Mobile Programming STMIK WIDYA UTAMA.'),
        actions: [
          TextButton(
            // Gunakan dialogContext untuk menutup
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(entries: entries, onDelete: _deleteEntry, onEdit: _editEntry),
      AddNotePage(onAdd: _addEntry),
      GalleryPage(entries: entries),
    ];

    return MaterialApp(
      title: 'Personal Journal',
      debugShowCheckedModeBanner: false,

      themeMode: _themeMode,

      // Tema Cerah (Light Mode)
      theme: ThemeData(
        fontFamily: 'Poppins',
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.grey[100],
        cardColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),

      // Tema Gelap (Dark Mode)
      darkTheme: ThemeData(
        fontFamily: 'Poppins',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1C1C1E),
        cardColor: const Color(0xFF2C2C2E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),

      // <--- PERBAIKAN 2: Bungkus Scaffold dengan Builder
      // Builder ini memberi kita 'context' baru (scaffoldContext)
      // yang berada di bawah MaterialApp, yang diperlukan untuk showDialog.
      home: Builder(builder: (scaffoldContext) {
        // <-- Ini context yang valid untuk dialog
        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _pageIcons[_selectedIndex],
                  size: 22, // Ukuran dari sebelumnya
                ),
                const SizedBox(width: 10),
                Text(
                  _pageTitles[_selectedIndex],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22, // Ukuran dari sebelumnya
                  ),
                ),
              ],
            ),

            // <--- PERUBAHAN: Mengubah 'actions' di AppBar
            actions: [
              // 1. Tombol Toggle Tema (Logo)
              IconButton(
                tooltip: 'Ubah Tema',
                icon: Icon(
                  // Tampilkan ikon bulan jika mode cerah, ikon matahari jika gelap
                  _themeMode == ThemeMode.light
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                ),
                onPressed: _toggleTheme, // Panggil fungsi toggle
              ),

              // 2. Tombol Elipsis (hanya untuk "Tentang")
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'about') {
                    // Gunakan 'scaffoldContext' dari Builder
                    _showAboutDialog(scaffoldContext);
                  }
                },
                itemBuilder: (context) => [
                  // Pilihan "Ubah Tema" sudah dihapus dari sini
                  const PopupMenuItem(
                    value: 'about',
                    child: Text('Tentang Aplikasi'),
                  ),
                ],
              ),
            ],
          ),
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: pages[_selectedIndex],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              setState(() => _selectedIndex = 1);
            },
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.add_circle_outline),
                activeIcon: Icon(Icons.add_circle),
                label: 'Tambah',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.photo_outlined),
                activeIcon: Icon(Icons.photo),
                label: 'Galeri',
              ),
            ],
          ),
        );
      }),
    );
  }
}
