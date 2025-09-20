import 'package:isar/isar.dart';
import 'package:sales_tracker/db/models/schemas.dart';
import 'package:sales_tracker/screens/filing/editFile.dart';

class MappedCategory {
  int id;
  IsarLinks<Product> products;

  late Map<int, Product> productMap = {};

  MappedCategory({
  required this.id,
  required this.products,
  }) {
   productMap = {
     for (Product p in products) p.id : p
   };
  }
}

class CartItem {
  double quantity;
  bool isSelected;
  int categoryId;
  Product product;
  String id;

  CartItem({
    this.quantity = 1,
    this.isSelected = false,
    required this.product,
    required this.categoryId,
    required this.id
  });

  void refresh() {
    quantity = 1;
    isSelected = false;
  }
}

class MSCError implements Exception {
  final String message;

  const MSCError(this.message);

  @override
  String toString() {
    return message;
  }
}


