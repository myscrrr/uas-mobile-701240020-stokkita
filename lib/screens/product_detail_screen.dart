
import 'product_edit_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<List<Map<String, dynamic>>> _variantsFuture;

  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _variantsFuture = DatabaseHelper.instance.getVariants(
      widget.product['id'] as int,
    );
  }

  Widget infoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              softWrap: true,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _hapusProduk() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Produk?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '${widget.product['name']}?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text(
                'Hapus',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await DatabaseHelper.instance.deleteProduct(
        widget.product['id'] as int,
      );

      if (!mounted) return;

      await context.read<ProductProvider>().loadProducts();

      if (!mounted) return;

      Navigator.pop(context);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus produk: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4EF),
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: const Color(0xFFF5F4EF),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.checkroom,
                    size: 45,
                    color: Color(0xFF244B39),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    product['name'],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product['category_name'],
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Informasi Varian dan Stok',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _variantsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const Text(
                  'Gagal mengambil data varian',
                );
              }

              final variants = snapshot.data ?? [];

              if (variants.isEmpty) {
                return const Text(
                  'Belum ada varian produk',
                );
              }

              return Column(
                children: variants.map((variant) {
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            variant['variant_name'] ?? 'Umum',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(),
                          infoItem(
                            'Ukuran',
                            variant['size'] ?? '-',
                          ),
                          infoItem(
                            'Warna',
                            variant['color'] ?? '-',
                          ),
                          infoItem(
                            'Harga Modal',
                            currencyFormat.format(
                              variant['capital_price'],
                            ),
                          ),
                          infoItem(
                            'Harga Jual',
                            currencyFormat.format(
                              variant['selling_price'],
                            ),
                          ),
                          infoItem(
                            'Stok Tersedia',
                            '${variant['stock']}',
                          ),
                          infoItem(
                            'Minimum Stok',
                            '${variant['minimum_stock']}',
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _hapusProduk,
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              label: const Text(
                'Hapus Produk',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FutureBuilder<List<Map<String, dynamic>>>(
        future: _variantsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const SizedBox.shrink();
          }

          return FloatingActionButton.extended(
            backgroundColor: const Color(0xFF244B39),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit),
            label: const Text('Edit Produk'),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductEditScreen(
                    product: product,
                    variant: snapshot.data!.first,
                  ),
                ),
              );

              if (result == true && mounted) {
                setState(() {
                  _variantsFuture =
                      DatabaseHelper.instance.getVariants(
                    product['id'] as int,
                  );
                });
              }
            },
          );
        },
      ),
    );
  }
}
