import 'package:hive/hive.dart';
part 'cart.g.dart';

@HiveType(typeId: 1)
class Cart {
  @HiveField(0)
  String name;
  @HiveField(1)
  String cartNumber;
  @HiveField(2)
  bool isDefault;

  Cart(this.name, this.cartNumber, this.isDefault);
}
