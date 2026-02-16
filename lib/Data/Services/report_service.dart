import 'package:financial_app/Data/Models/report.dart';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:hive/hive.dart';

class ReportService {
  final reportsBox = Hive.box<Report>('reports');
  final transactionsBox = Hive.box<Transaction>('transactions');

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  Future<void> addReport({
    required String title,
    required String description,
    required String reportType,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final int totalIncome = _calculateTotalIncome(startDate, endDate);
    final int totalExpense = _calculateTotalExpense(startDate, endDate);

    final report = Report(
      _generateId(),
      title,
      description,
      reportType,
      startDate,
      endDate,
      DateTime.now(),
      totalIncome: totalIncome,
      totalExpense: totalExpense,
    );

    await reportsBox.put(report.id, report);
  }

  List<Report> getAllReports() {
    final reports = reportsBox.values.toList();

    reports.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    return reports;
  }

  Report? getReportById(String id) {
    return reportsBox.get(id);
  }

  Future<void> deleteReport(String id) async {
    await reportsBox.delete(id);
  }

  Future<void> updateReport({
    required String id,
    required String title,
    required String description,
    required String reportType,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final report = reportsBox.get(id);
    if (report != null) {
      final int totalIncome = _calculateTotalIncome(startDate, endDate);
      final int totalExpense = _calculateTotalExpense(startDate, endDate);

      final updatedReport = Report(
        id,
        title,
        description,
        reportType,
        startDate,
        endDate,
        report.createdDate,
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        imageData: report.imageData,
      );

      await reportsBox.put(id, updatedReport);
    }
  }

  int _calculateTotalIncome(DateTime startDate, DateTime endDate) {
    return transactionsBox.values
        .where(
          (tx) =>
              tx.isIncome &&
              tx.date.isAfter(startDate) &&
              tx.date.isBefore(endDate.add(const Duration(days: 1))),
        )
        .fold(0, (sum, tx) => sum + tx.price);
  }

  int _calculateTotalExpense(DateTime startDate, DateTime endDate) {
    return transactionsBox.values
        .where(
          (tx) =>
              !tx.isIncome &&
              tx.date.isAfter(startDate) &&
              tx.date.isBefore(endDate.add(const Duration(days: 1))),
        )
        .fold(0, (sum, tx) => sum + tx.price);
  }

  List<Transaction> getTransactionsInRange(
    DateTime startDate,
    DateTime endDate,
  ) {
    final txs = transactionsBox.values
        .where(
          (tx) =>
              tx.date.isAfter(startDate) &&
              tx.date.isBefore(endDate.add(const Duration(days: 1))),
        )
        .toList();

    txs.sort((a, b) => b.date.compareTo(a.date));
    return txs;
  }

  List<Report> getReportsByDateRange(DateTime startDate, DateTime endDate) {
    return reportsBox.values
        .where(
          (report) =>
              report.createdDate.isAfter(startDate) &&
              report.createdDate.isBefore(endDate.add(const Duration(days: 1))),
        )
        .toList();
  }

  List<Report> getReportsByType(String reportType) {
    return reportsBox.values
        .where((report) => report.reportType == reportType)
        .toList();
  }

  int getTotalReportsCount() {
    return reportsBox.length;
  }

  Future<void> clearAllReports() async {
    await reportsBox.clear();
  }
}
