import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProductImage(File imageFile) async {
    String fileName = 'products/${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
    
    try {
      UploadTask uploadTask = _storage.ref(fileName).putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
      
    } on FirebaseException catch (e) {
      throw Exception('Görsel yüklenirken Firebase hatası: ${e.code}');
    } catch (e) {
      throw Exception('Görsel yüklenirken beklenmeyen hata: $e');
    }
  }
}