import 'package:flutter/foundation.dart';

class CartItem {
  final String id;
  final String name;
  final String packSize;
  final double unitPrice;
  int quantity;
  final String imagePath;
  final String weightPerUnit;
  final String? harvestSource;
  final String? category;

  CartItem({
    required this.id,
    required this.name,
    required this.packSize,
    required this.unitPrice,
    required this.quantity,
    required this.imagePath,
    required this.weightPerUnit,
    this.harvestSource,
    this.category,
  });

  double get totalPrice => unitPrice * quantity;

  CartItem copyWith({
    String? id,
    String? name,
    String? packSize,
    double? unitPrice,
    int? quantity,
    String? imagePath,
    String? weightPerUnit,
    String? harvestSource,
    String? category,
  }) {
    return CartItem(
      id: id ?? this.id,
      name: name ?? this.name,
      packSize: packSize ?? this.packSize,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      imagePath: imagePath ?? this.imagePath,
      weightPerUnit: weightPerUnit ?? this.weightPerUnit,
      harvestSource: harvestSource ?? this.harvestSource,
      category: category ?? this.category,
    );
  }
}

class CartManager extends ChangeNotifier {
  static final CartManager _instance = CartManager._internal();
  factory CartManager() => _instance;
  static CartManager get instance => _instance;

  CartManager._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get itemsSubtotal =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee => _items.isEmpty ? 0.0 : 20.0;

  double get handlingFee => _items.isEmpty ? 0.0 : 5.0;

  double get grandTotal =>
      _items.isEmpty ? 0.0 : (itemsSubtotal + deliveryFee + handlingFee);

  int getItemQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      return _items[index].quantity;
    }
    return 0;
  }

  void addItem({
    required String id,
    required String name,
    required String packSize,
    required double unitPrice,
    required String imagePath,
    required String weightPerUnit,
    String? harvestSource,
    String? category,
    int quantity = 1,
  }) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index].quantity += quantity;
    } else {
      _items.add(
        CartItem(
          id: id,
          name: name,
          packSize: packSize,
          unitPrice: unitPrice,
          quantity: quantity,
          imagePath: imagePath,
          weightPerUnit: weightPerUnit,
          harvestSource: harvestSource,
          category: category,
        ),
      );
    }
    notifyListeners();
  }

  void setItemQuantity({
    required String id,
    required String name,
    required String packSize,
    required double unitPrice,
    required String imagePath,
    required String weightPerUnit,
    String? harvestSource,
    String? category,
    required int quantity,
  }) {
    final index = _items.indexWhere((item) => item.id == id);
    if (quantity <= 0) {
      if (index != -1) {
        _items.removeAt(index);
        notifyListeners();
      }
      return;
    }

    if (index != -1) {
      _items[index].quantity = quantity;
    } else {
      _items.add(
        CartItem(
          id: id,
          name: name,
          packSize: packSize,
          unitPrice: unitPrice,
          quantity: quantity,
          imagePath: imagePath,
          weightPerUnit: weightPerUnit,
          harvestSource: harvestSource,
          category: category,
        ),
      );
    }
    notifyListeners();
  }

  void incrementItem(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementItem(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  CartItem? removeItem(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      final removed = _items.removeAt(index);
      notifyListeners();
      return removed;
    }
    return null;
  }

  void insertItem(int index, CartItem item) {
    if (index >= 0 && index <= _items.length) {
      _items.insert(index, item);
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void clearCart() {
    if (_items.isNotEmpty) {
      _items.clear();
      notifyListeners();
    }
  }
}
