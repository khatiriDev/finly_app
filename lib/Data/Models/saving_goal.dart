import 'package:hive/hive.dart';
part 'saving_goal.g.dart';

@HiveType(typeId: 3)
class SavingGoal {
  @HiveField(0)
  String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String description;
  @HiveField(3)
  int targetAmount;
  @HiveField(4)
  int currentAmount;
  @HiveField(5)
  DateTime createdDate;
  @HiveField(6)
  DateTime targetDate;
  @HiveField(7)
  String category;
  @HiveField(8)
  String icon;

  SavingGoal({
    required this.id,
    required this.title,
    required this.description,
    required this.targetAmount,
    required this.currentAmount,
    required this.createdDate,
    required this.targetDate,
    required this.category,
    required this.icon,
  });

  double getProgress() {
    if (targetAmount == 0) return 0;
    return (currentAmount / targetAmount).clamp(0, 1);
  }

  int getRemainingAmount() {
    return (targetAmount - currentAmount).clamp(0, targetAmount);
  }

  int getDaysRemaining() {
    return targetDate.difference(DateTime.now()).inDays;
  }
}
