
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../providers/category_provider.dart';

class ProductEditScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final Map<String, dynamic> variant;

  const ProductEditScreen({
    super.key,
    required this.product,
    required this.variant,
  });

  @override
  State<ProductEditScreen> createState() =>
      _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _variantController;
  late final TextEditingController _sizeController;
  late final TextEditingController _colorController;
  late final TextEditingController _capitalController;
  late final TextEditingController _sellingController;
  late final TextEditingController _minimumStockController;

  int? _selectedCategory;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final product = widget.product;
    final variant = widget.variant;

    _nameController = TextEditingController(
      text: product['name']?.toString() ?? '',
    );
    _variantController = TextEditingController(
      text: variant['variant_name']?.toString() ?? 'Umum',
    );
    _sizeController = TextEditingController(
      text: variant['size']?.toString() ?? '',
    );
    _colorController = TextEditingController(
      text: variant['color']?.toString() ?? '',
    );
    _capitalController = TextEditingController(
      text: variant['capital_price'].toString(),
    );
    _sellingController = TextEditingController(
      text: variant['selling_price'].toString(),
    );
    _minimumStockController = TextEditingController(
      text: variant['minimum_stock'].toString(),
    );

    _selectedCategory = product['category_id'] as int?;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _variantController.dispose();
    _sizeController.dispose();
    _colorController.dispose();
    _capitalController.dispose();
    _sellingController.dispose();
    _minimumStockController.dispose();
    super.dispose();
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    bool number = false,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: number
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (required &&
              (value == null || value.trim().isEmpty)) {
            return '$label wajib diisi';
          }

          if (number &&
              value != null &&
              value.isNotEmpty &&
              int.tryParse(value) == null) {
            return 'Masukkan angka yang valid';
          }

          return null;
        },
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori dulu')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final product = Product(
        categoryId: _selectedCategory!,
        name: _nameController.text.trim(),
        description: widget.product['description'] ?? '',
        image: widget.product['image'],
        createdAt: widget.product['created_at'],
        isActive: widget.product['is_active'],
      );

      await context.read<ProductProvider>().editProductWithVariant(
        productId: widget.product['id'] as int,
        variantId: widget.variant['id'] as int,
        product: product,
        variantName: _variantController.text.trim(),
        size: _sizeController.text.trim().isEmpty
            ? null
            : _sizeController.text.trim(),
        color: _colorController.text.trim().isEmpty
            ? null
            : _colorController.text.trim(),
        capitalPrice: int.parse(_capitalController.text),
        sellingPrice: int.parse(_sellingController.text),
        minimumStock: int.parse(_minimumStockController.text),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil diperbarui'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui produk: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>().categories;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4EF),
      appBar: AppBar(
        title: const Text('Edit Produk'),
        backgroundColor: const Color(0xFFF5F4EF),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            buildField(
              'Nama Produk',
              _nameController,
              required: true,
            ),

           DropdownButtonFormField<int>(
  key: ValueKey(_selectedCategory),
  initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: categories.map((category) {
                return DropdownMenuItem<int>(
                  value: category.id,
                  child: Text(category.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedCategory = value);
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'Informasi Varian',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            buildField(
              'Nama Varian',
              _variantController,
              required: true,
            ),
            buildField('Ukuran', _sizeController),
            buildField('Warna', _colorController),
            buildField(
              'Harga Modal',
              _capitalController,
              number: true,
              required: true,
            ),
            buildField(
              'Harga Jual',
              _sellingController,
              number: true,
              required: true,
            ),
            buildField(
              'Batas Minimum Stok',
              _minimumStockController,
              number: true,
              required: true,
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveChanges,
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Simpan Perubahan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
