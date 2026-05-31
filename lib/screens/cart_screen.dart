import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartScreen({super.key, required this.cartItems});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isCheckingOut = false;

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
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/checkout'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': 1, 
          'order_type': 'pickup', 
          'payment_method': 'cash_on_pickup',
          'items': widget.cartItems,
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan Berhasil Dibuat! Silakan ambil di warung.'), backgroundColor: Colors.green),
        );
        widget.cartItems.clear(); // Kosongkan keranjang
        Navigator.pop(context); // Kembali ke halaman utama
      } else {
        throw Exception('Gagal Checkout');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() { isCheckingOut = false; });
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