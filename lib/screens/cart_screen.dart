import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Ganti http dengan supabase

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartScreen({super.key, required this.cartItems});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isCheckingOut = false;
  
  // Memanggil mesin Supabase
  final supabase = Supabase.instance.client;

  int get calculateTotal {
    int total = 0;
    for (var item in widget.cartItems) {
      total += (item['price'] as int) * (item['quantity'] as int);
    }
    return total;
  }

  Future<void> checkoutOrder() async {
    if (widget.cartItems.isEmpty) return;

    setState(() { isCheckingOut = true; });

    try {
      // 1. Simpan data ke tabel 'orders' di Supabase
      final orderResponse = await supabase.from('orders').insert({
        'user_id': 1, // ID dummy sementara
        'invoice_number': 'INV-${DateTime.now().millisecondsSinceEpoch}',
        'total_amount': calculateTotal,
        'order_type': 'pickup',
        'status': 'pending'
      }).select().single(); // select().single() untuk mengembalikan ID order yang baru dibuat

      final orderId = orderResponse['id'];

      // 2. Siapkan rincian barang untuk dimasukkan ke 'order_items'
      final itemsToInsert = widget.cartItems.map((item) => {
        'order_id': orderId,
        'product_id': item['product_id'],
        'quantity': item['quantity'],
        'price': item['price'],
      }).toList();

      // 3. Simpan rincian barang ke tabel 'order_items'
      await supabase.from('order_items').insert(itemsToInsert);

      // INI DIA PELINDUNGNYA: Mencegah error context setelah await
      if (!mounted) return;

      // 4. Munculkan notifikasi sukses dan tutup halaman
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan Berhasil Dibuat! Silakan ambil di warung.'), backgroundColor: Colors.green),
      );
      widget.cartItems.clear(); // Kosongkan keranjang
      Navigator.pop(context); // Kembali ke halaman utama

    } catch (e) {
      // Pelindung context untuk bagian error
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() { isCheckingOut = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Belanja', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: widget.cartItems.isEmpty
          ? const Center(child: Text("Keranjangmu masih kosong"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = widget.cartItems[index];
                      return ListTile(
                        leading: const Icon(Icons.shopping_bag, color: Colors.green),
                        title: Text(item['name']),
                        subtitle: Text("Rp ${item['price']} x ${item['quantity']}"),
                        trailing: Text(
                          "Rp ${item['price'] * item['quantity']}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Total Bayar", style: TextStyle(color: Colors.grey)),
                          Text(
                            "Rp $calculateTotal",
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        ),
                        onPressed: isCheckingOut ? null : checkoutOrder,
                        child: isCheckingOut
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white))
                            : const Text("Checkout", style: TextStyle(color: Colors.white, fontSize: 16)),
                      )
                    ],
                  ),
                )
              ],
            ),
    );
  }
}