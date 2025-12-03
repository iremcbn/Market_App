import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../services/firestore_service.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  
  final List<Product> _cart = [];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Satış Ekranı')),
      
      body: StreamBuilder<List<Product>>(
        stream: _firestoreService.getProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Veri yüklenirken hata oluştu: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Henüz hiç ürün eklenmemiş.'));
          }

          final products = snapshot.data!;
          
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _ProductListItem(
                      key: ValueKey(product.id), 
                      product: product,
                      onAddToCart: _addToCart,
                    );
                  },
                ),
              ),
              
              const Divider(),
              
              _CartSummary(
                key: const ValueKey('CartSummary'),
                cart: _cart,
                onRemoveItem: _removeFromCart,
                onCompleteSale: _completeSale,
              ),
            ],
          );
        },
      ),
    );
  }
  
  void _addToCart(Product product) {
    if (product.id == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hata: Ürün ID\'si eksik, sepete eklenemez.')),
      );
      return;
    }
    
    setState(() {
      _cart.add(product);
    });
  }

  void _removeFromCart(int index) {
    setState(() {
      _cart.removeAt(index);
    });
  }
  
  Future<void> _completeSale() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sepet boş! Lütfen ürün ekleyin.')),
      );
      return;
    }

    try {
      final Map<String, List<Product>> groupedSales = {};
      
      for (var item in _cart) {
         if (item.id == null) continue; 
         
         if (!groupedSales.containsKey(item.id)) {
           groupedSales[item.id!] = [];
         }
         groupedSales[item.id]!.add(item);
      }

      for (var entry in groupedSales.entries) {
        final productId = entry.key;
        final items = entry.value;
        final totalQuantity = items.length; 
        final singleItem = items.first; 

        final revenue = singleItem.sellingPrice * totalQuantity;
        final cost = singleItem.purchasePrice * totalQuantity;
        final profit = revenue - cost;
        
        final newSale = Sale(
          productId: productId,
          productName: singleItem.name,
          quantity: totalQuantity,
          sellingPriceAtSale: singleItem.sellingPrice,
          purchasePriceAtSale: singleItem.purchasePrice,
          totalRevenue: revenue,
          profit: profit,
          saleDate: DateTime.now(),
        );

        await _firestoreService.addSale(newSale);
        await _firestoreService.updateProductStock(productId, totalQuantity);
      }
      
      setState(() {
        _cart.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Satış başarıyla tamamlandı ve stok güncellendi!')),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().contains('Yetersiz Stok') 
              ? e.toString() 
              : 'Satış işlemi sırasında beklenmeyen bir hata oluştu.',
          ),
        ),
      );
    }
  }
}

class _ProductListItem extends StatelessWidget {
  final Product product;
  final Function(Product) onAddToCart;

  const _ProductListItem({super.key, required this.product, required this.onAddToCart});
  
  @override
  Widget build(BuildContext context) {
    final stockColor = product.stockQuantity < 5 ? Colors.red : Colors.green;

    return ListTile(
      leading: product.imageUrl != null 
          ? CircleAvatar(backgroundImage: NetworkImage(product.imageUrl!))
          : const Icon(Icons.inventory_2),
      title: Text(product.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fiyat: ${product.sellingPrice} TL'),
          Text(
            'Stok: ${product.stockQuantity} adet', 
            style: TextStyle(color: stockColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.add_shopping_cart, color: Colors.indigo),
        onPressed: product.stockQuantity > 0 
            ? () => onAddToCart(product)
            : null, 
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final List<Product> cart;
  final Function(int) onRemoveItem;
  final Future<void> Function() onCompleteSale;

  const _CartSummary({
    super.key,
    required this.cart,
    required this.onRemoveItem,
    required this.onCompleteSale,
  });
  
  @override
  Widget build(BuildContext context) {
    final totalRevenue = cart.fold(0.0, (sum, item) => sum + item.sellingPrice);

    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.grey[100],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Sepetteki Ürün Adedi: ${cart.length}'),
          Text(
            'Toplam Ciro: ${totalRevenue.toStringAsFixed(2)} TL',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: onCompleteSale,
            icon: const Icon(Icons.receipt_long),
            label: const Text('Satışı Tamamla'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}