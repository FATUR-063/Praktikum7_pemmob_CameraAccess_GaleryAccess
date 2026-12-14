import 'dart:io';
import 'package:flutter/material.dart';
import '../services/photo_service.dart';

class PhotoDetailPage extends StatelessWidget {
  final File file;
  final bool allowDelete;

  const PhotoDetailPage({
    super.key,
    required this.file,
    this.allowDelete = true,
  });

  String _formatDate(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Foto?'),
        content: const Text('Foto ini akan dihapus permanen dari perangkat.'),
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

    if (confirmed != true) return;
    await PhotoService().deletePhoto(file);
    if (context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final modified = file.existsSync() ? file.lastModifiedSync() : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Foto'),
        actions: [
          if (allowDelete)
            IconButton(
              tooltip: 'Hapus foto',
              icon: const Icon(Icons.delete),
              onPressed: () => _confirmDelete(context),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: InteractiveViewer(
                child: Image.file(file),
              ),
            ),
          ),
          if (modified != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Diambil pada: ${_formatDate(modified)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
