import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../providers/category_provider.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _variantController = TextEditingController(text: 'Umum');
  final _sizeController = TextEditingController();
  final _colorController = TextEditingController();
  final _capitalController = TextEditingController();
  final _sellingController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _minimumStockController = TextEditingController(text: '5');

  int? _selectedCategory;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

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
    _stockController.dispose();
    _minimumStockController.dispose();
    super.dispose();
  }
Future<void> _addCategory() async {
  final controller = TextEditingController();

  final categoryProvider = context.read<CategoryProvider>();
  final messenger = ScaffoldMessenger.of(context);

  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Tambah Kategori'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama Kategori',
            hintText: 'Contoh: Outer',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, controller.text.trim());
            },
            child: const Text('Simpan'),
          ),
        ],
      );
    },
  );

  controller.dispose();

  if (!mounted) return;
  if (name == null || name.trim().isEmpty) return;

  try {
    await categoryProvider.addCategory(name.trim());

    if (!mounted) return;

    final categories = categoryProvider.categories;

    final newCategory = categories.firstWhere(
      (category) =>
          category.name.toLowerCase() == name.trim().toLowerCase(),
    );

    setState(() {
      _selectedCategory = newCategory.id;
    });

    messenger.showSnackBar(
      const SnackBar(content: Text('Kategori berhasil ditambahkan')),
    );
  } catch (e) {
    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(content: Text('Gagal menambahkan kategori: $e')),
    );
  }
}
 
Future<void> _saveProduct() async {
  if (!_formKey.currentState!.validate()) return;

  if (_selectedCategory == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pilih kategori produk dulu')),
    );
    return;
  }

  setState(() => _isSaving = true);

  try {
    final product = Product(
      categoryId: _selectedCategory!,
      name: _nameController.text.trim(),
      description: '',
      image: null,
      createdAt: DateTime.now().toIso8601String(),
      isActive: 1,
    );

    await context.read<ProductProvider>().addProductWithVariant(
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
      initialStock: int.parse(_stockController.text),
      minimumStock: int.parse(_minimumStockController.text),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Produk berhasil ditambahkan'),
      ),
    );

    Navigator.pop(context);
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal menyimpan produk: $e')),
    );
  } finally {
    if (mounted) {
      setState(() => _isSaving = false);
    }
  }
}


  Widget _buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    String? hint,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return '$label wajib diisi';
          }

          if (keyboardType == TextInputType.number &&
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

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>().categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Produk'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Informasi Produk',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            _buildField(
              'Nama Produk',
              _nameController,
              hint: 'Contoh: Kaos Polos',
              required: true,
            ),

            Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Expanded(
      child:DropdownButtonFormField<int>(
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
    ),
    const SizedBox(width: 8),
    IconButton(
      onPressed: _addCategory,
      icon: const Icon(Icons.add_circle),
      tooltip: 'Tambah Kategori',
      iconSize: 32,
    ),
  ],
),

            const SizedBox(height: 28),

            const Text(
              'Informasi Varian dan Stok Awal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            _buildField(
              'Nama Varian',
              _variantController,
              hint: 'Umum, Hitam, XL, dan sebagainya',
              required: true,
            ),

            _buildField(
              'Ukuran (Opsional)',
              _sizeController,
              hint: 'Contoh: M, L, XL',
            ),

            _buildField(
              'Warna (Opsional)',
              _colorController,
              hint: 'Contoh: Hitam',
            ),

            _buildField(
              'Harga Modal',
              _capitalController,
              keyboardType: TextInputType.number,
              required: true,
            ),

            _buildField(
              'Harga Jual',
              _sellingController,
              keyboardType: TextInputType.number,
              required: true,
            ),

            _buildField(
              'Stok Awal',
              _stockController,
              keyboardType: TextInputType.number,
              required: true,
            ),

            _buildField(
              'Batas Minimum Stok',
              _minimumStockController,
              keyboardType: TextInputType.number,
              required: true,
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProduct,
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Simpan Produk'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
