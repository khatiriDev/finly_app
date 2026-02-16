import 'package:hive/hive.dart';
part 'asset.g.dart';

@HiveType(typeId: 4)
class Asset {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String icon;

  @HiveField(3)
  int amount;

  @HiveField(4)
  DateTime createdDate;

  Asset({
    required this.id,
    required this.title,
    required this.icon,
    required this.amount,
    required this.createdDate,
  });
}
