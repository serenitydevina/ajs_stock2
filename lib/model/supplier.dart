import 'package:cloud_firestore/cloud_firestore.dart';
class Supplier {
  final String id;
  final String nama;
  final String brandId;
  final String alamat;
  final String telp;
  final DateTime createdAt;

  Supplier({
    required this.id,
    required this.nama,
    required this.brandId,
    required this.alamat,
    required this.telp,
    required this.createdAt,
  });

  factory Supplier.fromDocument(DocumentSnapshot doc){
    final data = doc.data() as Map<String, dynamic>;
    return Supplier(
      id: doc.id,
      nama: data['nama'] ?? '',
      brandId: data['brandId']??'',
      alamat: data['alamat']??'',
      telp: data['telp']??'',
      createdAt: DateTime.parse(data['createdAt']),
    );
  }
}