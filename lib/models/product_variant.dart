
class ProductVariant {
  final int? id;
  final int productId;
  final String variantName;
  final String? size;
  final String? color;
  final int capitalPrice;
  final int sellingPrice;
  final int stock;
  final int minimumStock;

  ProductVariant({
    this.id,
    required this.productId,
    required this.variantName,
    this.size,
    this.color,
    this.capitalPrice = 0,
    this.sellingPrice = 0,
    this.stock = 0,
    this.minimumStock = 5,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'variant_name': variantName,
      'size': size,
      'color': color,
      'capital_price': capitalPrice,
      'selling_price': sellingPrice,
      'stock': stock,
      'minimum_stock': minimumStock,
    };
  }

  factory ProductVariant.fromMap(Map<String, dynamic> map) {
    return ProductVariant(
      id: map['id'],
      productId: map['product_id'],
      variantName: map['variant_name'],
      size: map['size'],
      color: map['color'],
      capitalPrice: map['capital_price'],
      sellingPrice: map['selling_price'],
      stock: map['stock'],
      minimumStock: map['minimum_stock'],
    );
  }
}
