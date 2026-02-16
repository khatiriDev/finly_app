import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();
  static const int maxFileSizeByte = 3 * 1024 * 1024;
  static const String imageDirectoryName = "local_images";

  Future<String?> pickAndSaveImageFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile == null) {
        return null;
      }

      final File imageFile = File(pickedFile.path);
      final int fileSize = await imageFile.length();

      if (fileSize > maxFileSizeByte) {
        return null;
      }

      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final String imageDirPath = p.join(appDocDir.path, imageDirectoryName);
      final Directory imageDir = Directory(imageDirPath);
      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }
      final String fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${p.basename(imageFile.path)}';
      final String localPath = p.join(imageDirPath, fileName);

      final File localImage = await imageFile.copy(localPath);

      return localImage.path;
    } catch (e) {
      rethrow;
    }
  }
}
