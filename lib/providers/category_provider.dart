import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';
import '../models/category.dart';

class CategoryProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Category> _categories = [];

  List<Category> get categories => _categories;

  Future<void> loadCategories() async {
    final data = await _database.getCategories();

    _categories = data
        .map((item) => Category.fromMap(item))
        .toList();

    notifyListeners();
  }

  Future<void> addCategory(String name) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty) return;

    await _database.insertCategory(cleanName);
    await loadCategories();
  }
}
