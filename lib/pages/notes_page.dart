import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/note_model.dart';
import '../services/db_helper.dart';
import '../services/photo_service.dart';
import 'photo_detail_page.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final PhotoService _photoService = PhotoService();
  List<Note> _notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await DbHelper.instance.getNotes();
    if (!mounted) return;
    setState(() => _notes = notes);
  }

  Future<void> _deleteNote(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: Text("Hapus catatan '${note.title}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || note.id == null) return;
    await DbHelper.instance.deleteNote(note.id!);
    await _loadNotes();
  }

  Future<void> _showAddNoteSheet() async {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    String? attachedPath;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tambah Catatan Bergambar',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Judul Catatan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: contentCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Isi Catatan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                if (attachedPath != null && File(attachedPath!).existsSync())
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(attachedPath!),
                        height: 140,
                        fit: BoxFit.cover,
                        cacheWidth: 600,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.photo_camera),
                        label: const Text('Kamera'),
                        onPressed: () async {
                          FocusScope.of(ctx).unfocus();
                          final file =
                              await _photoService.addPhoto(ImageSource.camera);
                          if (file != null && ctx.mounted) {
                            setSheetState(() => attachedPath = file.path);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Galeri'),
                        onPressed: () async {
                          FocusScope.of(ctx).unfocus();
                          final file =
                              await _photoService.addPhoto(ImageSource.gallery);
                          if (file != null && ctx.mounted) {
                            setSheetState(() => attachedPath = file.path);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    final content = contentCtrl.text.trim();
                    if (title.isEmpty) return;

                    await DbHelper.instance.insertNote(
                      Note(
                        title: title,
                        content: content,
                        imagePath: attachedPath,
                        createdAt: DateTime.now().toIso8601String(),
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  child: const Text('Simpan Catatan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    titleCtrl.dispose();
    contentCtrl.dispose();
    if (saved == true) await _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Bergambar')),
      body: _notes.isEmpty
          ? const Center(child: Text('Belum ada catatan. Tekan tombol +'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final note = _notes[index];
                final hasPhoto = note.imagePath != null &&
                    File(note.imagePath!).existsSync();

                return Card(
                  child: ListTile(
                    leading: hasPhoto
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.file(
                              File(note.imagePath!),
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              cacheWidth: 160,
                            ),
                          )
                        : const CircleAvatar(
                            child: Icon(Icons.note_outlined),
                          ),
                    title: Text(
                      note.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      note.content.isEmpty ? '(Tanpa isi)' : note.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: hasPhoto
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PhotoDetailPage(
                                  file: File(note.imagePath!),
                                  allowDelete: false,
                                ),
                              ),
                            )
                        : null,
                    trailing: IconButton(
                      tooltip: 'Hapus catatan',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteNote(note),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddNoteSheet,
        child: const Icon(Icons.note_add),
      ),
    );
  }
}
