import 'package:flutter_test/flutter_test.dart';
import 'package:fotoku/models/note_model.dart';

void main() {
  test('Note toMap dan fromMap menjaga kolom image_path', () {
    const note = Note(
      id: 1,
      title: 'Struk Belanja',
      content: 'Belanja alat tulis kampus',
      imagePath: '/data/user/0/com.example.fotoku/app_flutter/photos/foto_1.jpg',
      createdAt: '2026-12-14T03:45:00',
    );

    final map = note.toMap();
    expect(map['image_path'], note.imagePath);

    final parsed = Note.fromMap(map);
    expect(parsed.id, 1);
    expect(parsed.title, 'Struk Belanja');
    expect(parsed.imagePath, note.imagePath);
  });

  test('Note mendukung catatan tanpa foto (image_path null)', () {
    final parsed = Note.fromMap({
      'id': 2,
      'title': 'Catatan Teks',
      'content': 'Tanpa lampiran foto',
      'image_path': null,
      'created_at': '2026-12-14T03:46:00',
    });

    expect(parsed.imagePath, isNull);
  });
}
