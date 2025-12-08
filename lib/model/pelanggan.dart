import 'package:cloud_firestore/cloud_firestore.dart';
class Pelanggan {
  final String id;
  final String nama;
  final String asal;
  final String alamat;
  final String telp;
  final DateTime createdAt;
  //final String uid;

  Pelanggan({
    required this.id,
    required this.nama,
    required this.asal,
    required this.alamat,
    required this.telp,
    required this.createdAt,
    //required this.uid,
  });

  factory Pelanggan.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Pelanggan(
      id: doc.id,
      nama: data['nama']?? "",
      asal: data['asal']??"",
      alamat: data['alamat']??"",
      telp: data['telp']??"",
      createdAt: DateTime.parse(data['createdAt']), 
      //uid: '',
    );
  }
}