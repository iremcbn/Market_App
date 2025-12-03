import 'package:cloud_firestore/cloud_firestore.dart';

class Sale {
  final String? id; 
  final String productId; 
  final String productName; 
  final int quantity; 
  final double sellingPriceAtSale; 
  final double purchasePriceAtSale; 
  final double totalRevenue; 
  final double profit;
  final DateTime saleDate; 

  Sale({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.sellingPriceAtSale,
    required this.purchasePriceAtSale,
    required this.totalRevenue,
    required this.profit,
    required this.saleDate,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'sellingPriceAtSale': sellingPriceAtSale,
      'purchasePriceAtSale': purchasePriceAtSale,
      'totalRevenue': totalRevenue,
      'profit': profit,
      'saleDate': saleDate,
    };
  }

  static Sale fromFirestore(Map<String, dynamic> firestore, String id) {
    return Sale(
      id: id,
      productId: firestore['productId'] as String,
      productName: firestore['productName'] as String,
      quantity: (firestore['quantity'] as num).toInt(), 
      sellingPriceAtSale: (firestore['sellingPriceAtSale'] as num).toDouble(),
      purchasePriceAtSale: (firestore['purchasePriceAtSale'] as num).toDouble(),
      totalRevenue: (firestore['totalRevenue'] as num).toDouble(),
      profit: (firestore['profit'] as num).toDouble(),
      saleDate: (firestore['saleDate'] as Timestamp).toDate(),
    );
  }
}