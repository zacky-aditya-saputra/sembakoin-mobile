import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
import 'cart_screen.dart'; // Pastikan file cart_screen.dart sudah ada di folder yang sama

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> products = [];
  bool isLoading = true;
  
  // Variabel untuk menyimpan barang yang masuk keranjang
  List<Map<String, dynamic>> cartItems = []; 

  final supabase = Supabase.instance.client; //benarkah???

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      // LANGKAH 3: Minta data ke Supabase 
      // (Logika: Dari tabel 'products', pilih semua data)
      final response = await supabase.from('products').select();

      // LANGKAH 4: Simpan datanya ke layar
      setState(() {
        products = response; // Langsung masukkan, tidak perlu di-decode JSON lagi!
        isLoading = false;
      });
    } catch (e) {
      setState(() { isLoading = false; });
      print("Error Supabase: $e");
    }
  }

  // Fungsi sakti untuk menambahkan barang ke keranjang
  void addToCart(dynamic product) {
    try {
      setState(() {
        String currentProductId = product['id'].toString();
        int index = cartItems.indexWhere((item) => item['product_id'].toString() == currentProductId);
        
        if (index != -1) {
          cartItems[index]['quantity'] += 1; 
        } else {
          cartItems.add({
            'product_id': product['id'],
            'name': product['name'].toString(),
            'price': int.parse(product['price'].toString()),
            'quantity': 1,
          }); 
        }
      });

      // Munculkan notifikasi sukses di bawah layar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product['name']} masuk keranjang!'),
          duration: const Duration(milliseconds: 1500),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print("Error saat menambah ke keranjang: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Warung Sembakoin',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        actions: [
          // Ikon Keranjang dengan angka merah
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black87),
                onPressed: () {
                  // Berpindah ke CartScreen saat keranjang diklik
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CartScreen(cartItems: cartItems)),
                  ).then((value) => setState((){})); 
                },
              ),
              if (cartItems.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text(
                      '${cartItems.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
            ],
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? const Center(child: Text("Belum ada produk"))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Katalog Produk", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.65, 
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 1)],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[100],
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                      ),
                                      child: const Icon(Icons.inventory, size: 48, color: Colors.green),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(product['name'], style: const TextStyle(fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 4),
                                        Text("Rp ${product['price']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                            // INI KUNCI UTAMANYA: Memanggil fungsi addToCart saat diklik
                                            onPressed: () => addToCart(product), 
                                            child: const Text("Tambah", style: TextStyle(color: Colors.white)),
                                          ),
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}