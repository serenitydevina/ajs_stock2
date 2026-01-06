import 'package:ajs_stock2/services/notifikasi_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StokService {
  // static Future<void> updateStok({
  //   required String barangId,
  //   required int operator,
  //   required String namaBarang,
  // }) async{
  //   final Barang = FirebaseFirestore.instance.collection('Barang').doc(barangId);
  //   //await Barang.update({'stok': FieldValue.increment(operator)});
  //   await FirebaseFirestore.instance.runTransaction((tr) async{
  //     final snap = await tr.get(Barang);
  //     final stok = snap['stok'];
  //     final newStok = stok + operator;
  //     final bool notifikasi = snap['notifikasi']?? false;

  //     tr.update(Barang, {'stok': newStok});

  //     if(newStok <=10 && !notifikasi){
  //       await NotifikasiService.sendNotifikasi(
  //         namaBarang: namaBarang, 
  //         stok: newStok
  //         );
  //         tr.update(Barang, {'notifikasi': true});
  //     } 
  //     if(newStok > 10 && notifikasi){
  //       tr.update(Barang, {'notifikasi': false});
  //     }
  //   });
  // }

  static Future<void> updateStok({
  required String barangId,
  required int operator,
  required String namaBarang,
}) async {
  final barangRef =
      FirebaseFirestore.instance.collection('Barang').doc(barangId);

 // bool shouldNotify = false;
  int newStok = 0;

  await FirebaseFirestore.instance.runTransaction((tr) async {
    final snap = await tr.get(barangRef);

    // final stok = snap['stok'];
    final data = snap.data() as Map<String, dynamic>;
final int stok = (data['stok'] ?? 0) as int;
    //final notifikasi = snap['notifikasi'] ?? false;

    newStok = stok + operator;
    if (newStok < 0) {
    throw 'Stok tidak mencukupi';
  }
    tr.update(barangRef, {'stok': newStok});

    if (newStok <= 10  ) {
      //shouldNotify = true;
      tr.update(barangRef, {'notifikasi': true});
    }

    if (newStok > 10  ) {
      tr.update(barangRef, {'notifikasi': false});
    }
  });

  // 🔔 KIRIM NOTIFIKASI DI LUAR TRANSACTION
  // if (shouldNotify) {
  //   await NotifikasiService.sendNotifikasi(
  //     namaBarang: namaBarang,
  //     stok: newStok,
  //   );
  // }
}

  static Future<void> checkAndNotify({
    required String barangId,
    required String namaBarang,
  }) async {
    final Barang = FirebaseFirestore.instance.collection('Barang').doc(barangId);
    final snap = await Barang.get();
    final stok = snap['stok'];
    final notifikasi = snap['notifikasi']?? false;
    if(stok <= 10 && !notifikasi){
      await NotifikasiService.sendNotifikasi(
        namaBarang: namaBarang, 
        stok: stok
        );
        //await snap.reference.update({'notifikasi': true});
        await Barang.update({'notifikasi': true});
        if (stok > 10 && notifikasi) {
    await Barang.update({'notifikasi': false});
  }
    }
  }

}