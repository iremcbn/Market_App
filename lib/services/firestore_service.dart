import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/sale.dart'; 

class FirestoreService {
  final CollectionReference productsCollection = 
      FirebaseFirestore.instance.collection('products');
  
  final CollectionReference salesCollection = 
      FirebaseFirestore.instance.collection('sales');
      
  Future<void> addProduct(Product product) async {
    await productsCollection.add(product.toFirestore());
  }

  Stream<List<Product>> getProducts() {
    return productsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data() as Map<String, dynamic>, 
          doc.id
        );
      }).toList();
    });
  }

  Future<void> addSale(Sale sale) async {
    await salesCollection.add(sale.toFirestore());
  }

  Future<void> updateProductStock(String productId, int soldQuantity) async {
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final productRef = productsCollection.doc(productId);
      final productSnapshot = await transaction.get(productRef);
      
      if (!productSnapshot.exists) {
        throw Exception("Ürün bulunamadı!");
      }

      final currentStock = productSnapshot.get('stockQuantity') as int;
      final newStock = currentStock - soldQuantity;

      if (newStock < 0) {
        throw Exception("Yetersiz Stok! Mevcut: $currentStock");
      }

      transaction.update(productRef, {'stockQuantity': newStock});
    });
  }

  Stream<List<Sale>> getSalesByDateRange({required DateTime startDate, required DateTime endDate}) {
    final Query query = salesCollection
        .where('saleDate', isGreaterThanOrEqualTo: startDate)
        .where('saleDate', isLessThanOrEqualTo: endDate)
        .orderBy('saleDate', descending: true);

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Sale.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }
}