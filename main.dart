
// Personal Journal - Flutter (single-file demo)
// Save as lib/main.dart in a new Flutter project.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const PersonalJournalApp());
}

class JournalEntry {
  String title;
  String note;
  DateTime dateTime;
  File? image;

  JournalEntry({
    required this.title,
    required this.note,
    required this.dateTime,
    this.image,
  });
}

class PersonalJournalApp extends StatelessWidget {
  const PersonalJournalApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Journal',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({Key? key}) : super(key: key);

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  final List<JournalEntry> _entries = [];

  final _pages = [
    const HomePage(),
    const AddNotePlaceholder(),
    const GalleryPage(),
  ];

  void _openAddNote() async {
    final newEntry = await Navigator.push<JournalEntry?>(
      context,
      MaterialPageRoute(builder: (_) => AddNotePage()),
    );

    if (newEntry != null) {
      setState(() => _entries.add(newEntry));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Build pages with props by index
    final List<Widget> pages = [
      HomePage(entries: _entries, onDelete: (i) => setState(() => _entries.removeAt(i))),
      AddNotePlaceholder(onOpen: _openAddNote),
      GalleryPage(entries: _entries),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Journal'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'about') {
                showAboutDialog(
                  context: context,
                  applicationName: 'Personal Journal',
                  applicationVersion: '1.0',
                  children: [const Text('A simple journaling demo for UTS.')],
                );
              }
            },
            itemBuilder: (_) => [const PopupMenuItem(value: 'about', child: Text('About'))],
          )
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: pages[_currentIndex],
      ),
      floatingActionButton: _currentIndex != 1
          ? FloatingActionButton(
              onPressed: _openAddNote,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.note_add), label: 'Add'),
          BottomNavigationBarItem(icon: Icon(Icons.photo_library), label: 'Gallery'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final List<JournalEntry> entries;
  final void Function(int)? onDelete;
  const HomePage({Key? key, this.entries = const [], this.onDelete}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: entries.isEmpty
          ? Center(child: Text('No journal entries yet. Tap + to add one.', style: Theme.of(context).textTheme.titleMedium))
          : ListView.builder(
              itemCount: entries.length,
              itemBuilder: (context, i) {
                final e = entries[i];
                return Card(
                  key: ValueKey(e.dateTime.toIso8601String()),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: e.image != null ? Image.file(e.image!, width: 56, height: 56, fit: BoxFit.cover) : const Icon(Icons.note),
                    title: Text(e.title),
                    subtitle: Text('${e.note}\n${_formatDate(e.dateTime)}', maxLines: 2, overflow: TextOverflow.ellipsis),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'delete' && onDelete != null) onDelete!(i);
                      },
                      itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Delete'))],
                    ),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(e.title),
                          content: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (e.image != null) Image.file(e.image!),
                                const SizedBox(height: 8),
                                Text(e.note),
                                const SizedBox(height: 8),
                                Text(_formatDate(e.dateTime), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  static String _formatDate(DateTime dt) => '${dt.year}-${_two(dt.month)}-${_two(dt.day)} ${_two(dt.hour)}:${_two(dt.minute)}';
  static String _two(int v) => v.toString().padLeft(2, '0');
}

class AddNotePlaceholder extends StatelessWidget {
  final VoidCallback? onOpen;
  const AddNotePlaceholder({Key? key, this.onOpen}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: onOpen,
        icon: const Icon(Icons.add),
        label: const Text('Open Add Note'),
      ),
    );
  }
}

class AddNotePage extends StatefulWidget {
  const AddNotePage({Key? key}) : super(key: key);

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final _titleCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _selected = DateTime.now();
  File? _pickedImage;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? f = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, maxHeight: 1200);
    if (f != null) setState(() => _pickedImage = File(f.path));
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: _selected, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d != null) setState(() => _selected = DateTime(d.year, d.month, d.day, _selected.hour, _selected.minute));
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_selected));
    if (t != null) setState(() => _selected = DateTime(_selected.year, _selected.month, _selected.day, t.hour, t.minute));
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    final note = _noteCtrl.text.trim();
    if (title.isEmpty && note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a title or note')));
      return;
    }

    final entry = JournalEntry(title: title.isEmpty ? 'Untitled' : title, note: note, dateTime: _selected, image: _pickedImage);
    Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Note')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 8),
            TextField(controller: _noteCtrl, decoration: const InputDecoration(labelText: 'Note'), maxLines: 6),
            const SizedBox(height: 12),
            Row(children: [
              ElevatedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today), label: const Text('Pick Date')),
              const SizedBox(width: 8),
              ElevatedButton.icon(onPressed: _pickTime, icon: const Icon(Icons.access_time), label: const Text('Pick Time')),
            ]),
            const SizedBox(height: 12),
            _pickedImage == null
                ? OutlinedButton.icon(onPressed: _pickImage, icon: const Icon(Icons.photo), label: const Text('Pick Photo'))
                : Column(children: [Image.file(_pickedImage!), TextButton(onPressed: () => setState(() => _pickedImage = null), child: const Text('Remove Photo'))]),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}

class GalleryPage extends StatelessWidget {
  final List<JournalEntry> entries;
  const GalleryPage({Key? key, this.entries = const []}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final pics = entries.where((e) => e.image != null).map((e) => e.image!).toList();
    if (pics.isEmpty) return const Center(child: Text('No photos yet.'));

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
      itemCount: pics.length,
      itemBuilder: (context, i) => GestureDetector(
        onTap: () => showDialog(context: context, builder: (_) => Dialog(child: Image.file(pics[i]))),
        child: Image.file(pics[i], fit: BoxFit.cover),
      ),
    );
  }
}

// End of file
