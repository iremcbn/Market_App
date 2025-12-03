import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String? id; 
  final String name;
  final String barcode;
  final double purchasePrice;
  final double sellingPrice;
  final String? imageUrl; 
  final int stockQuantity; 
  final DateTime createdAt;

  Product({
    this.id,
    required this.name,
    required this.barcode,
    required this.purchasePrice,
    required this.sellingPrice,
    this.imageUrl,
    required this.stockQuantity,
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'barcode': barcode,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'imageUrl': imageUrl,
      'stockQuantity': stockQuantity,
      'createdAt': createdAt,
    };
  }

  static Product fromFirestore(Map<String, dynamic> firestore, String id) {
    return Product(
      id: id,
      name: firestore['name'] as String,
      barcode: firestore['barcode'] as String,
      purchasePrice: (firestore['purchasePrice'] as num).toDouble(),
      sellingPrice: (firestore['sellingPrice'] as num).toDouble(),
      imageUrl: firestore['imageUrl'] as String?,
      stockQuantity: (firestore['stockQuantity'] as num).toInt(),
      createdAt: (firestore['createdAt'] as Timestamp).toDate(),
    );
  }
}