
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  late Future<List<Map<String, dynamic>>> _stockFuture;

  @override
  void initState() {
    super.initState();
    _loadStock();
  }

  void _loadStock() {
    _stockFuture = DatabaseHelper.instance.getAllStock();
  }

  Future<void> _changeStock(
    Map<String, dynamic> item,
    String type,
  ) async {
    final quantityController = TextEditingController();
    final noteController = TextEditingController();

    final quantity = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(type == 'IN' ? 'Stok Masuk' : 'Stok Keluar'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item['product_name'].toString()),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(
                  labelText: 'Keterangan',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final value = int.tryParse(
                  quantityController.text.trim(),
                );

                if (value == null || value <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Masukkan jumlah yang valid'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, value);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    final note = noteController.text.trim();
    quantityController.dispose();
    noteController.dispose();

    if (quantity == null || !mounted) return;

    try {
      await DatabaseHelper.instance.changeStock(
        variantId: item['variant_id'] as int,
        type: type,
        quantity: quantity,
        note: note,
      );

      if (!mounted) return;

      setState(_loadStock);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok berhasil diperbarui')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui stok: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4EF),
      appBar: AppBar(
        title: const Text(
          'Manajemen Stok',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF5F4EF),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _stockFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal mengambil stok: ${snapshot.error}'),
            );
          }

          final stocks = snapshot.data ?? [];

          if (stocks.isEmpty) {
            return const Center(
              child: Text('Belum ada data stok'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: stocks.length,
            itemBuilder: (context, index) {
              final item = stocks[index];
              final stock = item['stock'] as int;
              final minimum = item['minimum_stock'] as int;
              final low = stock <= minimum;

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['product_name'].toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${item['category_name']} • '
                        '${item['variant_name']}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Ukuran: ${item['size'] ?? '-'}'
                        '   |   Warna: ${item['color'] ?? '-'}',
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Stok tersedia'),
                          Text(
                            '$stock pcs',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: low
                                  ? Colors.red
                                  : const Color(0xFF244B39),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        low
                            ? 'Stok menipis! Minimum: $minimum pcs'
                            : 'Minimum stok: $minimum pcs',
                        style: TextStyle(
                          color: low ? Colors.red : Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _changeStock(item, 'IN'),
                              icon: const Icon(Icons.add),
                              label: const Text('Stok Masuk'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF244B39),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _changeStock(item, 'OUT'),
                              icon: const Icon(Icons.remove),
                              label: const Text('Stok Keluar'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
