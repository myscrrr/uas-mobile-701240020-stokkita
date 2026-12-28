
class Product {
  final int? id;
  final int categoryId;
  final String name;
  final String? description;
  final String? image;
  final String createdAt;
  final int isActive;

  Product({
    this.id,
    required this.categoryId,
    required this.name,
    this.description,
    this.image,
    required this.createdAt,
    this.isActive = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'image': image,
      'created_at': createdAt,
      'is_active': isActive,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      categoryId: map['category_id'],
      name: map['name'],
      description: map['description'],
      image: map['image'],
      createdAt: map['created_at'],
      isActive: map['is_active'],
    );
  }
}
