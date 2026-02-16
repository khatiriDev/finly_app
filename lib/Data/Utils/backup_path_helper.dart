import 'dart:io';
import 'package:path_provider/path_provider.dart';

class BackupPathHelper {
  static Future<Directory> getBackupDirectory() async {
    Directory? directory;

    if (Platform.isAndroid) {
      try {
        final downloadsDir = await getDownloadsDirectory();
        if (downloadsDir != null && await downloadsDir.exists()) {
          directory = downloadsDir;
        } else {
          directory = await getExternalStorageDirectory();
        }
      } catch (e) {
        directory = Directory('/storage/emulated/0/Documents');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      }
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    final finlyBackupDir = Directory('${directory?.path}/Finly/Backups');

    try {
      if (!await finlyBackupDir.exists()) {
        await finlyBackupDir.create(recursive: true);
      }
    } catch (e) {

      return Directory(directory!.path);
    }

    return finlyBackupDir;
  }

  static Future<String> getDisplayPath() async {
    final backupDir = await getBackupDirectory();

    final parts = backupDir.path.split('/');
    final finlyIndex = parts.lastIndexOf('Finly');
    if (finlyIndex != -1) {
      return parts.skip(finlyIndex).join('/');
    }
    return 'Finly/Backups';
  }
}
