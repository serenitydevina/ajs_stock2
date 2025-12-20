import 'package:cloud_firestore/cloud_firestore.dart';

class Barang {
  final String id;
  final String nama;
  final String brandId;
  final String brandNama;
  final String kategori;
  final String harga;
  final int stok;
  final String gambarUrl;
  final String lokasi;
  final String deskripsi;
  final DateTime createdAt;
  
  Barang({
    required this.id,
    required this.nama,
    required this.brandId,
    required this.brandNama,
    required this.kategori,
    required this.harga,
    required this.stok,
    required this.gambarUrl,
    required this.lokasi,
    required this.deskripsi,
    required this.createdAt,
});

factory Barang.fromDocument(DocumentSnapshot doc){
  final data = doc.data() as Map<String, dynamic>;
  return Barang(
    id: doc.id, 
    nama: data['nama'] ?? '', 
    brandId: data['brandId'] ?? '', 
    brandNama: data['brandNama'] ?? '',
    kategori: data['kategori'] ?? '',
    harga: data['harga'] ?? '', 
    stok: data['stok'] ?? 0, 
    gambarUrl: data['gambarUrl'] ?? '', 
    lokasi: data['lokasi'] ?? '', 
    deskripsi: data['deskripsi'] ?? '', 
    createdAt: DateTime.parse(data['createdAt']),
  );
}
}