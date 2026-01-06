import 'package:cloud_firestore/cloud_firestore.dart';

class ItemTransaksi{
  //final String id;
  final String barangId;
  final String barangNama;
  final int jumlah;

ItemTransaksi({
  //required this.id,
  required this.barangId,
  required this.barangNama,
  required this.jumlah,

});
factory ItemTransaksi.fromDocument(DocumentSnapshot doc){
  final data = Map<String, dynamic>.from(doc.data() as Map);
  return ItemTransaksi(
   //id: doc.id,
    barangId: data['barangId']??'',
    barangNama: data['barangNama']??'',
    jumlah: data['jumlah'] ?? 0,
  );
}

Map<String, dynamic> toMap() => {
  'barangId': barangId,
  'barangNama': barangNama,
  'jumlah': jumlah,
};
}
