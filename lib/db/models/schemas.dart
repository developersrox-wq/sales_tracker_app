import 'package:isar/isar.dart';

part 'schemas.g.dart';

@Collection()
class ProductImage {
  Id id = Isar.autoIncrement;
  late String downloadUrl;
  late String? imageName;
  late String? hash;

  ProductImage({required this.downloadUrl, this.imageName, this.hash});
}

@Collection()
class ProductSubType {
  Id id;

  final IsarLink<ProductImage> image = IsarLink<ProductImage>();
  late String displayName;
  late double price;
  double? profit;

  ProductSubType({
    required this.id,
    required this.displayName,
    required this.price,
    this.profit,
  });
}

@Collection()
class Product {
  Id id;
  String name;
  double? profit;
  double? price;
  int? selectedSubItemId;

  final IsarLink<ProductImage> image = IsarLink<ProductImage>();
  final IsarLinks<ProductSubType> subTypes = IsarLinks<ProductSubType>();

  dynamic getSelectedItem() {
    if (hasSubTypes) {
      if (selectedSubItemId == null) {
        selectedSubItemId = subTypes.first.id;
        return subTypes.first;
      }
      return subTypes.firstWhere(
        (ProductSubType el) => el.id == selectedSubItemId,
      );
    }
    return this;
  }

  ProductSubType? getSubItemData(int id) {
    if (!hasSubTypes) return null;
    ProductSubType? subItem = subTypes.firstWhere(
      (ProductSubType el) => el.id == id,
    );
    return subItem;
  }

  void changeSelectedSubItemId(int id) {
    selectedSubItemId = id;
  }

  Product({
    required this.id,
    required this.name,
    this.profit,
    this.price,
    this.selectedSubItemId,
  });

  bool get hasSubTypes => subTypes.isNotEmpty;
}

@Collection()
class Category {
  Id id;
  String name;
  String? imageName;
  double mode;

  final IsarLinks<Product> products = IsarLinks<Product>();

  Category({required this.id, required this.name, this.mode = 0, this.imageName});
}

@collection
class Item {
  Id id = Isar.autoIncrement;

  @Index()
  int categoryId;
  @Index()
  int productId;
  @Index()
  int? subProductId;

  double quantity;

  Item({
    required this.categoryId,
    required this.productId,
    this.subProductId,
    required this.quantity,
  });
}

@collection
class soldItem {
  Id id = Isar.autoIncrement;

  final IsarLinks<Item> items = IsarLinks<Item>();
  late double discount;

  @Index()
  late DateTime createdAt;

  // Constructor
  soldItem({required this.createdAt, this.discount = 0});
}
