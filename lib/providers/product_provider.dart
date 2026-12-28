
import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/product.dart';

class ProductProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Map<String, dynamic>> _products = [];

  List<Map<String, dynamic>> get products => _products;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // Mengambil semua produk
  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _products = await _database.getProducts();
    } catch (e) {
      debugPrint('Gagal mengambil produk: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Menambahkan produk beserta variasi dan stok awal
  Future<void> addProductWithVariant({
    required Product product,
    required String variantName,
    String? size,
    String? color,
    required int capitalPrice,
    required int sellingPrice,
    required int initialStock,
    required int minimumStock,
  }) async {
    await _database.insertProductWithVariant(
      productData: product.toMap(),
      variantName: variantName,
      size: size,
      color: color,
      capitalPrice: capitalPrice,
      sellingPrice: sellingPrice,
      initialStock: initialStock,
      minimumStock: minimumStock,
    );

    await loadProducts();
  }

  // Mengedit produk dan varian
  Future<void> editProductWithVariant({
    required int productId,
    required int variantId,
    required Product product,
    required String variantName,
    String? size,
    String? color,
    required int capitalPrice,
    required int sellingPrice,
    required int minimumStock,
  }) async {
    await _database.updateProductWithVariant(
      productId: productId,
      variantId: variantId,
      productData: product.toMap(),
      variantData: {
        'variant_name': variantName,
        'size': size,
        'color': color,
        'capital_price': capitalPrice,
        'selling_price': sellingPrice,
        'minimum_stock': minimumStock,
      },
    );

    await loadProducts();
  }


  // Mengubah produk
  Future<void> editProduct(int id, Product product) async {
    await _database.updateProduct(id, product.toMap());
    await loadProducts();
  }

  // Menghapus produk
  Future<void> removeProduct(int id) async {
    await _database.deleteProduct(id);
    await loadProducts();
  }
}
