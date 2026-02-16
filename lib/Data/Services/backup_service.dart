import 'dart:convert';
import 'dart:io';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:financial_app/Data/Models/cart.dart';
import 'package:financial_app/Data/Models/report.dart';
import 'package:financial_app/Data/Models/saving_goal.dart';
import 'package:financial_app/Data/Utils/backup_path_helper.dart';
import 'package:hive/hive.dart';

class BackupService {
  Future<Map<String, dynamic>> exportData() async {
    try {
      final transactionsBox = Hive.box<Transaction>('transactions');
      final cartsBox = Hive.box<Cart>('carts');
      final reportsBox = Hive.box<Report>('reports');
      final appDataBox = Hive.box<dynamic>('app_data');

      final transactions = transactionsBox.values.map((t) {
        return {
          'id': t.id,
          'isIncome': t.isIncome,
          'price': t.price,
          'date': t.date.toIso8601String(),
          'category': t.category,
          'description': t.description,
          'paymentMethod': t.paymentMethod,
          'cartName': t.cartName,
        };
      }).toList();

      final carts = cartsBox.values.map((c) {
        return {
          'name': c.name,
          'cartNumber': c.cartNumber,
          'isDefault': c.isDefault,
        };
      }).toList();

      final reports = reportsBox.values.map((r) {
        return {
          'id': r.id,
          'title': r.title,
          'description': r.description,
          'reportType': r.reportType,
          'startDate': r.startDate.toIso8601String(),
          'endDate': r.endDate.toIso8601String(),
          'createdDate': r.createdDate.toIso8601String(),
          'totalIncome': r.totalIncome,
          'totalExpense': r.totalExpense,
        };
      }).toList();

      final savingsBox = Hive.box<SavingGoal>('saving_goals');
      final savings = savingsBox.values.map((s) {
        return {
          'id': s.id,
          'title': s.title,
          'description': s.description,
          'targetAmount': s.targetAmount,
          'currentAmount': s.currentAmount,
          'createdDate': s.createdDate.toIso8601String(),
          'targetDate': s.targetDate.toIso8601String(),
          'category': s.category,
          'icon': s.icon,
        };
      }).toList();

      final appData = <String, dynamic>{};
      for (var key in appDataBox.keys) {
        appData[key.toString()] = appDataBox.get(key);
      }

      return {
        'version': '1.0.0',
        'timestamp': DateTime.now().toIso8601String(),
        'jalaliDate': _getJalaliDate(),
        'data': {
          'transactions': transactions,
          'carts': carts,
          'reports': reports,
          'savings': savings,
          'appData': appData,
        },
      };
    } catch (e) {
      throw Exception('خطا در صادرات داده‌ها: $e');
    }
  }

  Future<File> saveBackupFile(Map<String, dynamic> backupData) async {
    try {
      final backupDir = await BackupPathHelper.getBackupDirectory();


      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'finly_backup_$timestamp.json';
      final file = File('${backupDir.path}/$fileName');

      final jsonString = jsonEncode(backupData);

      await file.writeAsString(jsonString);

      if (await file.exists()) {
      } else {
        throw Exception('فایل پس از نوشتن وجود ندارد!');
      }

      return file;
    } catch (e) {
      throw Exception('خطا در ذخیره فایل: $e');
    }
  }

  Future<File> createAndSaveBackup() async {
    final backupData = await exportData();
    return await saveBackupFile(backupData);
  }

  Future<List<File>> getBackupFiles() async {
    try {
      final backupDir = await BackupPathHelper.getBackupDirectory();

      if (!await backupDir.exists()) {
        return [];
      }

      final files = backupDir.listSync();
      final backupFiles = files
          .whereType<File>()
          .where((file) => file.path.endsWith('.json'))
          .toList();

      backupFiles.sort(
        (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
      );

      return backupFiles;
    } catch (e) {
      throw Exception('خطا در دریافت فایل‌های backup: $e');
    }
  }

  Future<Map<String, dynamic>> getBackupInfo(File file) async {
    try {
      final content = await file.readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;
      return data;
    } catch (e) {
      throw Exception('خطا در خواندن فایل backup: $e');
    }
  }

  String _getJalaliDate() {
    final now = DateTime.now();

    int jalaliYear = now.year - 1600;
    int month = now.month;
    int day = now.day;

    String formattedDate =
        '$jalaliYear/${month.toString().padLeft(2, '0')}/${day.toString().padLeft(2, '0')}';

    return formattedDate
        .replaceAll('0', '۰')
        .replaceAll('1', '۱')
        .replaceAll('2', '۲')
        .replaceAll('3', '۳')
        .replaceAll('4', '۴')
        .replaceAll('5', '۵')
        .replaceAll('6', '۶')
        .replaceAll('7', '۷')
        .replaceAll('8', '۸')
        .replaceAll('9', '۹');
  }

  Future<void> shareBackupFile(File file) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      throw Exception('خطا در اشتراک‌گذاری فایل: $e');
    }
  }
}
