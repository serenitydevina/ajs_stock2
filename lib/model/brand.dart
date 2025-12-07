import 'package:cloud_firestore/cloud_firestore.dart';

class Brand {
  final String id;
  final String nama;
  final String gambarUrl;
  final DateTime createdAt;

  Brand({
    required this.id,
    required this.nama,
    required this.gambarUrl,
    required this.createdAt,
  });

  factory Brand.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return Brand(
      id: snapshot.id,
      nama: data['nama'] ?? '',
      gambarUrl: data['gambarUrl'] ?? '',
      createdAt: DateTime.parse(data['createdAt']),
    );
  }
}