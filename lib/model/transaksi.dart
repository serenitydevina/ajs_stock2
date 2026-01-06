import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/model/enums/tipe_transaksi.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

DateTime parseDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.parse(value);
  throw Exception('Unknown date format');
}
class Transaksi {
  final String id;
  //final String barangId;
 // final TipeTransaksi tipeTransaksi;
  final JenisTransaksi jenisTransaksi;
  final String nama;
  final DateTime tanggalTransaksi;
  //final int jumlah;
  final DateTime createdAt;
  //final String userId;


Transaksi({
  required this.id,
  //required this.barangId,
  required this.nama,
  required this.tanggalTransaksi,
  //required this.jumlah,
  required this.createdAt,
  //required this.tipeTransaksi,
  required this.jenisTransaksi,
  //required this.userId,
});



factory Transaksi.fromDocument(DocumentSnapshot doc){
  final data = doc.data() as Map<String, dynamic>;
  return Transaksi(
    id: doc.id, 
    nama: data['nama'] ?? '', 
    //barangId: data['barangId'] ?? '', 
    // tipeTransaksi: TipeTransaksi.values.firstWhere(
    //     (e) => e.name == data['tipeTransaksi'],
    //   ),
      jenisTransaksi: JenisTransaksi.values.firstWhere(
        (e) => e.name == data['jenisTransaksi'],
      ),
    tanggalTransaksi: parseDate(data['tanggalTransaksi']),
    //jumlah: data['jumlah'],
    createdAt: parseDate(data['createdAt']),
    //userId: data['userId']?? "",
  );
}
}
