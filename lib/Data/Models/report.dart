import 'package:hive/hive.dart';
part 'report.g.dart';

@HiveType(typeId: 2)
class Report {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String reportType; // monthly, yearly, custom

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  DateTime endDate;

  @HiveField(6)
  DateTime createdDate;

  @HiveField(7)
  int totalIncome;

  @HiveField(8)
  int totalExpense;

  @HiveField(9)
  String? imageData;

  Report(
    this.id,
    this.title,
    this.description,
    this.reportType,
    this.startDate,
    this.endDate,
    this.createdDate, {
    this.totalIncome = 0,
    this.totalExpense = 0,
    this.imageData,
  });

  int get balance => totalIncome - totalExpense;

  String get reportTypeLabel {
    switch (reportType) {
      case 'monthly':
        return 'ماهیانه';
      case 'yearly':
        return 'سالانه';
      case 'custom':
        return 'سفارشی';
      default:
        return reportType;
    }
  }
}
