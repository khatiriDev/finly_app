import 'dart:convert';
import 'dart:io';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:financial_app/Data/Models/cart.dart';
import 'package:financial_app/Data/Models/report.dart';
import 'package:financial_app/Data/Models/saving_goal.dart';
import 'package:hive/hive.dart';

class RestoreService {
  Future<Map<String, dynamic>> loadBackupFile(File file) async {
    try {
      final content = await file.readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;

      if (!data.containsKey('version')) {
        throw Exception('فایل backup معتبر نیست');
      }

      return data;
    } catch (e) {
      throw Exception('خطا در خواندن فایل: $e');
    }
  }

  Future<void> restoreFromBackup(
    Map<String, dynamic> backupData, {
    bool clearExisting = false,
  }) async {
    try {
      final transactionsBox = Hive.box<Transaction>('transactions');
      final cartsBox = Hive.box<Cart>('carts');
      final reportsBox = Hive.box<Report>('reports');
      final appDataBox = Hive.box<dynamic>('app_data');

      if (clearExisting) {
        await transactionsBox.clear();
        await cartsBox.clear();
        await reportsBox.clear();
      }

      final data = backupData['data'] as Map<String, dynamic>;

      if (data.containsKey('transactions')) {
        final transactions = data['transactions'] as List;
        for (final txData in transactions) {
          try {
            final transaction = Transaction(
              txData['id'] ?? '',
              txData['isIncome'] ?? true,
              txData['price'] ?? 0,
              DateTime.parse(
                txData['date'] ?? DateTime.now().toIso8601String(),
              ),
              txData['category'] ?? '',
              txData['description'] ?? '',
              '',
              paymentMethod: txData['paymentMethod'] ?? 'cash',
              cartName: txData['cartName'] ?? '',
            );
            await transactionsBox.add(transaction);
          } catch (e) {
            throw Exception('خطا در بازیابی transaction: $e');
          }
        }
      }
      if (data.containsKey('carts')) {
        final carts = data['carts'] as List;
        for (final cartData in carts) {
          try {
            final cart = Cart(
              cartData['name'] ?? '',
              cartData['cartNumber'] ?? '',
              cartData['isDefault'] ?? false,
            );
            await cartsBox.add(cart);
          } catch (e) {
            throw Exception('خطا در بازیابی cart: $e');
          }
        }
      }

      if (data.containsKey('reports')) {
        final reports = data['reports'] as List;
        for (final reportData in reports) {
          try {
            final report = Report(
              reportData['id'] ?? '',
              reportData['title'] ?? '',
              reportData['description'] ?? '',
              reportData['reportType'] ?? 'custom',
              DateTime.parse(
                reportData['startDate'] ?? DateTime.now().toIso8601String(),
              ),
              DateTime.parse(
                reportData['endDate'] ?? DateTime.now().toIso8601String(),
              ),
              DateTime.parse(
                reportData['createdDate'] ?? DateTime.now().toIso8601String(),
              ),
              totalIncome: reportData['totalIncome'] ?? 0,
              totalExpense: reportData['totalExpense'] ?? 0,
            );
            await reportsBox.put(report.id, report);
          } catch (e) {
            throw Exception('خطا در بازیابی report: $e');
          }
        }
      }

      if (data.containsKey('savings')) {
        final savings = data['savings'] as List;
        final savingBox = Hive.box<SavingGoal>('saving_goals');
        for (final sData in savings) {
          try {
            final saving = SavingGoal(
              id: sData['id'] ?? '',
              title: sData['title'] ?? '',
              description: sData['description'] ?? '',
              targetAmount: sData['targetAmount'] ?? 0,
              currentAmount: sData['currentAmount'] ?? 0,
              createdDate: DateTime.parse(
                sData['createdDate'] ?? DateTime.now().toIso8601String(),
              ),
              targetDate: DateTime.parse(
                sData['targetDate'] ?? DateTime.now().toIso8601String(),
              ),
              category: sData['category'] ?? '',
              icon: sData['icon'] ?? '',
            );
            await savingBox.add(saving);
          } catch (e) {
            throw Exception('خطا در بازیابی saving goal: $e');
          }
        }
      }

      if (data.containsKey('appData')) {
        final appData = data['appData'] as Map<String, dynamic>;
        for (var entry in appData.entries) {
          try {
            await appDataBox.put(entry.key, entry.value);
          } catch (e) {
            throw Exception('خطا در بازیابی app data: $e');
          }
        }
      }
    } catch (e) {
      throw Exception('خطا در بازیابی داده‌ها: $e');
    }
  }

  Future<void> restoreFromFile(File file, {bool clearExisting = false}) async {
    final backupData = await loadBackupFile(file);
    await restoreFromBackup(backupData, clearExisting: clearExisting);
  }

  Future<Map<String, dynamic>> getBackupSummary(File file) async {
    try {
      final backupData = await loadBackupFile(file);
      final data = backupData['data'] as Map<String, dynamic>;

      final transactions = (data['transactions'] as List?) ?? [];
      final carts = (data['carts'] as List?) ?? [];
      final reports = (data['reports'] as List?) ?? [];
      final savings = (data['savings'] as List?) ?? [];

      int totalIncome = 0;
      int totalExpense = 0;

      for (final tx in transactions) {
        if (tx['isIncome'] == true) {
          totalIncome += (tx['price'] ?? 0) as int;
        } else {
          totalExpense += (tx['price'] ?? 0) as int;
        }
      }

      return {
        'timestamp': backupData['timestamp'] ?? '',
        'jalaliDate': backupData['jalaliDate'] ?? '',
        'transactionsCount': transactions.length,
        'cartsCount': carts.length,
        'reportsCount': reports.length,
        'savingsCount': savings.length,
        'totalIncome': totalIncome,
        'totalExpense': totalExpense,
        'balance': totalIncome - totalExpense,
      };
    } catch (e) {
      throw Exception('خطا در دریافت خلاصه: $e');
    }
  }

  Future<void> deleteAllData() async {
    try {
      final transactionsBox = Hive.box<Transaction>('transactions');
      final cartsBox = Hive.box<Cart>('carts');
      final reportsBox = Hive.box<Report>('reports');
      final savingBox = Hive.box<SavingGoal>('saving_goals');
      final appDataBox = Hive.box<dynamic>('app_data');

      await transactionsBox.clear();
      await cartsBox.clear();
      await reportsBox.clear();
      await savingBox.clear();
      await appDataBox.clear();
    } catch (e) {
      throw Exception('خطا در حذف داده‌ها: $e');
    }
  }
}
