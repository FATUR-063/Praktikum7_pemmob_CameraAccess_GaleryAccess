import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PhotoService {
  final ImagePicker _picker = ImagePicker();

  // Folder permanen: <dokumen aplikasi>/photos
  Future<Directory> _photoDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'photos'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _saveToPermanent(XFile picked, [int index = 0]) async {
    final dir = await _photoDir();
    final rawExt = p.extension(picked.path);
    final ext = rawExt.isEmpty ? '.jpg' : rawExt;
    final fileName =
        'foto_${DateTime.now().microsecondsSinceEpoch}_$index$ext';
    return File(picked.path).copy(p.join(dir.path, fileName));
  }

  // Ambil satu foto dari kamera atau galeri, lalu salin ke folder permanen
  Future<File?> addPhoto(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 75,
    );
    if (picked == null) return null;
    return _saveToPermanent(picked);
  }

  // Tugas 3: Ambil banyak foto sekaligus dari galeri
  Future<List<File>> addMultiplePhotos() async {
    final List<XFile> pickedList = await _picker.pickMultiImage(
      maxWidth: 800,
      imageQuality: 75,
    );
    final saved = <File>[];
    for (var i = 0; i < pickedList.length; i++) {
      saved.add(await _saveToPermanent(pickedList[i], i));
    }
    return saved;
  }

  // Nilai tambahan: pulihkan foto jika Android menutup aplikasi saat kamera terbuka
  Future<List<File>> retrieveLostPhotos() async {
    if (!Platform.isAndroid) return [];
    final LostDataResponse response = await _picker.retrieveLostData();
    if (response.isEmpty || response.files == null) return [];

    final recovered = <File>[];
    final files = response.files!;
    for (var i = 0; i < files.length; i++) {
      recovered.add(await _saveToPermanent(files[i], i));
    }
    return recovered;
  }

  // Baca semua foto secara async, terbaru di depan
  Future<List<File>> loadPhotos() async {
    final dir = await _photoDir();
    final entities = await dir.list().toList();
    final files = entities.whereType<File>().toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<void> deletePhoto(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }
}
