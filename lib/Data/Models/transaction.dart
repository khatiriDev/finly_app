import 'package:hive/hive.dart';
part 'transaction.g.dart';

@HiveType(typeId: 0)
class Transaction {
  @HiveField(0)
  String id;
  @HiveField(1)
  bool isIncome;
  @HiveField(2)
  int price;
  @HiveField(3)
  DateTime date;
  @HiveField(4)
  String category;
  @HiveField(5)
  String description;
  @HiveField(6)
  String imagePath;
  @HiveField(7)
  String paymentMethod;
  @HiveField(8)
  String cartName;

  Transaction(
    this.id,
    this.isIncome,
    this.price,
    this.date,
    this.category,
    this.description,
    this.imagePath, {
    this.paymentMethod = "cash",
    this.cartName = "",
  });
}
