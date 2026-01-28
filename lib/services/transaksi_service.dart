import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/model/itemTransaksi.dart';
import 'package:ajs_stock2/model/transaksi.dart';
import 'package:ajs_stock2/services/stok_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TransaksiService {
  static Future<String> generateKodeMasuk(JenisTransaksi jenis) async {
    final ref = FirebaseFirestore.instance
        .collection('Counters')
        .doc('transaksi');

    return FirebaseFirestore.instance.runTransaction((tr) async {
      final snap = await tr.get(ref);
      int lastMasuk = (snap.data()?['lastMasuk'] ?? 0) as int;
     // final lastDate = snap.data()?['lastMasukDate'] as String?;
      final lastMonth = snap.data()?['lastMonth'] as String?;
      
      // final next = lastMasuk + 1;

      //tr.set(ref, {'lastMasuk': next}, SetOptions(merge: true));

      final now = DateTime.now();
     final yy = now.year.toString().substring(2);
      final mm = now.month.toString().padLeft(2, '0');
      final tanggal =
          '${yy}${mm}';
      if (lastMonth != tanggal) {
              lastMasuk = 0;
              }
              final next = lastMasuk + 1;

        tr.set(ref, {'lastMasuk': next, 'lastMonth': tanggal}, SetOptions(merge: true));


      return '${jenis.kode} / AJS - ${tanggal}${next.toString().padLeft(3, '0')}';
    });
  }

  static Future<String> generateKodeKeluar(JenisTransaksi jenis) async {
    final ref = FirebaseFirestore.instance
        .collection('Counters')
        .doc('transaksi');

    return FirebaseFirestore.instance.runTransaction((tr) async {
      final snap = await tr.get(ref);
      // final lastDate = snap.data()?['lastKeluarDate'] as String?;
      final lastMonth = snap.data()?['lastMonth'] as String?;
      int lastKeluar = (snap.data()?['lastKeluar'] ?? 0) as int;
      // final next = lastKeluar + 1;

      // tr.set(ref, {'lastKeluar': next}, SetOptions(merge: true));

      final now = DateTime.now();
      final yy = now.year.toString().substring(2);
      final mm = now.month.toString().padLeft(2, '0');
      final tanggal =
          '${yy}${mm}';
      if (lastMonth != tanggal) {
              lastKeluar = 0;
              }
              final next = lastKeluar + 1;

        tr.set(ref, {'lastKeluar': next, 'lastMonth': tanggal}, SetOptions(merge: true));

      return '${jenis.kode} / AJS - ${tanggal}${next.toString().padLeft(3, '0')}';
    });
  }

  static Future<void> TambahTransaksiMasuk({
    required String supplierId,
    required String supplierNama,
    required List<ItemTransaksi> items,
    //required String tanggal,
    required DateTime tanggalTransaksi,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    // if (supplier == null ||
    //     items.isEmpty ||
    //     tanggal.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Semua field harus diisi')),
    //   );
    //   return;
    // }

    final firestore = FirebaseFirestore.instance;
    //final batch = firestore.batch();
    final transaksiRef = firestore.collection('Transaksi').doc();
    final kodeTransaksi = await generateKodeMasuk(JenisTransaksi.masuk);
    await firestore.runTransaction((tr) async {
      tr.set(transaksiRef, {
        'kode': kodeTransaksi,
        'namaId': supplierId,
        'nama': supplierNama,
        'jenisTransaksi': JenisTransaksi.masuk.name,
        //'tanggal': tanggal,
        'tanggalTransaksi': Timestamp.fromDate(
        DateTime(
          tanggalTransaksi.year,
          tanggalTransaksi.month,
          tanggalTransaksi.day,
        ),
      ),

        'createdAt': DateTime.now(),
        'userId': uid,
      });

      for (var item in items) {
        tr.set(transaksiRef.collection('Items').doc(), item.toMap());
      }
    });

    for (var item in items) {
      await StokService.updateStok(
        barangId: item.barangId,
        operator: item.jumlah,
        namaBarang: item.barangNama,
      );
    }
  }

//   static Future<void> TambahTransaksiMasuk({
//   required String supplierId,
//   required String supplierNama,
//   required List<ItemTransaksi> items,
//   required DateTime tanggalTransaksi,
// }) async {
//   final uid = FirebaseAuth.instance.currentUser?.uid;
//   if (uid == null) return;

//   final firestore = FirebaseFirestore.instance;
//   final counterRef =
//       firestore.collection('Counters').doc('transaksi');
//   final transaksiRef = firestore.collection('Transaksi').doc();

//   await firestore.runTransaction((tr) async {
//     // ===== COUNTER =====
//     final counterSnap = await tr.get(counterRef);
//     int lastMasuk = (counterSnap['lastMasuk'] ?? 0);
//     final lastMonth = counterSnap['lastMonth'] as String?;

//     final now = DateTime.now();
//     final yy = now.year.toString().substring(2);
//     final mm = now.month.toString().padLeft(2, '0');
//     final periode = '$yy$mm';

//     if (lastMonth != periode) lastMasuk = 0;
//     final next = lastMasuk + 1;

//     final kode =
//         '${JenisTransaksi.masuk.kode} / AJS - ${periode}${next.toString().padLeft(3, '0')}';

//     // ===== SIMPAN TRANSAKSI =====
//     tr.set(transaksiRef, {
//       'kode': kode,
//       'namaId': supplierId,
//       'nama': supplierNama,
//       'jenisTransaksi': JenisTransaksi.masuk.name,
//       'tanggalTransaksi': Timestamp.fromDate(
//         DateTime(
//           tanggalTransaksi.year,
//           tanggalTransaksi.month,
//           tanggalTransaksi.day,
//         ),
//       ),
//       'createdAt': DateTime.now(),
//       'userId': uid,
//     });

//     // ===== ITEMS + UPDATE STOK =====
//     for (final item in items) {
//       final barangRef =
//           firestore.collection('Barang').doc(item.barangId);

//       // simpan item
//       tr.set(
//         transaksiRef.collection('Items').doc(),
//         item.toMap(),
//       );

//       // baca stok sekarang
//       final snap = await tr.get(barangRef);
//       final int stok = (snap['stok'] ?? 0) as int;

//       final newStok = stok + item.jumlah;

//       // update stok
//       tr.update(barangRef, {
//         'stok': newStok,
//         'notifikasi': newStok <= 10,
//       });
//     }

//     // ===== UPDATE COUNTER =====
//     tr.set(counterRef, {
//       'lastMasuk': next,
//       'lastMonth': periode,
//     }, SetOptions(merge: true));
//   });
// }


  // static Future<void> tambahTransaksiKeluar({
  //   required String pelangganId,
  //   required String pelangganNama,
  //   required List<ItemTransaksi> items,
  //   // required String tanggal,
  //   required DateTime tanggalTransaksi,
  // }) async {
  //   final uid = FirebaseAuth.instance.currentUser?.uid;
  //   if (uid == null) return;
  //   final firestore = FirebaseFirestore.instance;
  //   final kodeTransaksi = await generateKodeKeluar(JenisTransaksi.keluar);
  //   // try {
  //   await firestore.runTransaction((transaction) async {
  //     final transaksiRef = firestore.collection('Transaksi').doc();
  //     final Map<String, int> stokawal = {};

  //     // for (final item in items) {
  //     //   final barangRef = firestore.collection('Barang').doc(item.barangId);
  //     //   final barangSnap = await transaction.get(barangRef);

  //     //   if (!barangSnap.exists) {
  //     //     throw Exception('Barang ${item.barangId} tidak ditemukan');
  //     //   }

  //     //   stokawal[item.barangId] = barangSnap['stok'] as int;
  //     // }

  //     // for (var item in items) {
  //     //   // final barangRef = firestore.collection('Barang').doc(item.barangId);
  //     //   // final barangSnap = await transaction.get(barangRef);

  //     //   // final stok = stokawal['stok'] as int;

  //     //   final stokRaw = stokawal[item.barangId];

  //     //   final int stok =
  //     //       stokRaw is int ? stokRaw : int.tryParse(stokRaw.toString()) ?? 0;

  //     //   if (stok < item.jumlah) {
  //     //     throw Exception('Stok ${item.barangNama} tidak mencukupi');
  //     //   }
  //     // }

  //     transaction.set(transaksiRef, {
  //       'kode': kodeTransaksi,
  //       'namaId' :pelangganId,
  //       'nama': pelangganNama,
  //       'jenisTransaksi': JenisTransaksi.keluar.name,
  //       //'tanggal': tanggal,
  //        'tanggalTransaksi': Timestamp.fromDate(
  //       DateTime(
  //         tanggalTransaksi.year,
  //         tanggalTransaksi.month,
  //         tanggalTransaksi.day,
  //       ),
  //     ),

  //       'createdAt': DateTime.now(),
  //       'userId': uid,
  //     });

      
  //     for (final item in items) {
  //       transaction.set(transaksiRef.collection('Items').doc(), item.toMap());
  //       await StokService.updateStok(
  //         barangId: item.barangId,
  //         operator: -item.jumlah,
  //         namaBarang: item.barangNama,
  //       );
  //       // final barangRef = firestore.collection('Barang').doc(item.barangId);
  //       // //final barangSnap = await transaction.get(barangRef);
  //       // transaction.update(barangRef, {
  //       //   'stok': stokawal[item.barangId]! - item.jumlah,
  //       // });

  //       // transaction.set(transaksiRef.collection('Items').doc(), item.toMap());
  //     }
  //   });

  //   // for(final item in items){
  //   //   await StokService.checkAndNotify(
  //   //     barangId: item.barangId,
  //   //     namaBarang: item.barangNama,
  //   //   );
  //   // }
  //   // } catch (e) {
  //   //   print(e);
  //   // }
  // }

  static Future<void> tambahTransaksiKeluar({
  required String pelangganId,
  required String pelangganNama,
  required List<ItemTransaksi> items,
  required DateTime tanggalTransaksi,
}) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;

  final firestore = FirebaseFirestore.instance;
  final counterRef =
      firestore.collection('Counters').doc('transaksi');
  final transaksiRef = firestore.collection('Transaksi').doc();

  await firestore.runTransaction((tr) async {
    // ===== COUNTER =====
    final counterSnap = await tr.get(counterRef);
    int lastKeluar = (counterSnap['lastKeluar'] ?? 0);
    final lastMonth = counterSnap['lastMonth'] as String?;

    final now = DateTime.now();
    final yy = now.year.toString().substring(2);
    final mm = now.month.toString().padLeft(2, '0');
    final periode = '$yy$mm';

    if (lastMonth != periode) lastKeluar = 0;
    final next = lastKeluar + 1;

    final kode =
        '${JenisTransaksi.keluar.kode} / AJS - ${periode}${next.toString().padLeft(3, '0')}';

    // ===== READ & VALIDASI STOK =====
    final Map<String, int> stokAwal = {};

    for (final item in items) {
      final barangRef =
          firestore.collection('Barang').doc(item.barangId);
      final snap = await tr.get(barangRef);

      if (!snap.exists) {
        throw 'Barang ${item.barangNama} tidak ditemukan';
      }

      final int stok = (snap['stok'] ?? 0) as int;

      if (stok < item.jumlah) {
        throw 
            // 'Stok ${item.barangNama} tidak mencukupi';
            'Stok tidak mencukupi';
      }

      stokAwal[item.barangId] = stok;
    }

    // ===== SIMPAN TRANSAKSI =====
    tr.set(transaksiRef, {
      'kode': kode,
      'namaId': pelangganId,
      'nama': pelangganNama,
      'jenisTransaksi': JenisTransaksi.keluar.name,
      'tanggalTransaksi': Timestamp.fromDate(
        DateTime(
          tanggalTransaksi.year,
          tanggalTransaksi.month,
          tanggalTransaksi.day,
        ),
      ),
      'createdAt': DateTime.now(),
      'userId': uid,
    });

    for (final item in items) {
      tr.set(
        transaksiRef.collection('Items').doc(),
        item.toMap(),
      );
    }

    // ===== UPDATE STOK =====
    for (final item in items) {
      final barangRef =
          firestore.collection('Barang').doc(item.barangId);

      final newStok = stokAwal[item.barangId]! - item.jumlah;

      tr.update(barangRef, {
        'stok': newStok,
        'notifikasi': newStok <= 10,
      });
    }

    // ===== UPDATE COUNTER =====
    tr.set(counterRef, {
      'lastKeluar': next,
      'lastMonth': periode,
    }, SetOptions(merge: true));
  });
}


  static Future<void> editTransaksiMasuk({
    required String supplierId,
    required String transaksiId,
    required String supplierNama,
    // required String tanggal,
    required DateTime tanggalTransaksi,
    //required List<ItemTransaksi> itemsLama,
    required List<ItemTransaksi> itemsBaru,
  }) async {
    final firestore = FirebaseFirestore.instance;
    final transaksiRef = firestore.collection('Transaksi').doc(transaksiId);
    //final transaksiDoc = await transaksiRef.collection("Items").get();
    final itemLamaSnap =
        await firestore
            .collection('Transaksi')
            .doc(transaksiId)
            .collection('Items')
            .get();
    final itemLama =
        itemLamaSnap.docs.map((doc) => ItemTransaksi.fromDocument(doc)).toList();

    await firestore.runTransaction((tr) async {
      //final itemLama = await tr.get(transaksiRef.collection('Items'));
      tr.update(transaksiRef, {
        'namaId': supplierId,
        'nama': supplierNama,
        //'tanggal': tanggal,
         'tanggalTransaksi': Timestamp.fromDate(
        DateTime(
          tanggalTransaksi.year,
          tanggalTransaksi.month,
          tanggalTransaksi.day,
        ),
      ),

        'updatedAt': DateTime.now(),
      });

      // for (var item in itemLama) {
      //   tr.update(firestore.collection('Barang').doc(item.barangId), {
      //     'stok': FieldValue.increment(-item.jumlah),
      //   });
      // }
      for (final doc in itemLamaSnap.docs) {
        tr.delete(doc.reference);
      }
      

      for (var item in itemsBaru) {
        tr.set(
          firestore
              .collection('Transaksi')
              .doc(transaksiId)
              .collection('Items')
              .doc(),
          item.toMap(),
        );


      //tr.update(transaksiRef, {'nama': supplier, 'tanggal': tanggal});
      // for (var item in itemsBaru) {
        // tr.set(
        //   firestore
        //       .collection('Transaksi')
        //       .doc(transaksiId)
        //       .collection('Items')
        //       .doc(),
        //   item.toMap(),
        // );

        // tr.update(firestore.collection('Barang').doc(item.barangId), {
        //   'stok': FieldValue.increment(item.jumlah),
        // });
      }
    });

    // for(final item in itemLama){
    //   await StokService.updateStok(
    //     barangId: item.barangId,
    //     operator: -item.jumlah,
    //     namaBarang: item.barangNama,
    //   );
    // }
    // for (var item in itemsBaru) {
    //   await StokService.updateStok(
    //     barangId: item.barangId,
    //     operator: item.jumlah,
    //     namaBarang: item.barangNama,
    //   );
    // }

    final Map<String, ItemTransaksi> mapLama = {
      for(var item in itemLama) item.barangId: item,
    };
     final Map<String, ItemTransaksi> mapBaru = {
    for (var i in itemsBaru) i.barangId: i
  };

  final semuaBarangId = {
    ...mapLama.keys,
    ...mapBaru.keys,
  };
  for (final barangId in semuaBarangId) {
    final lama = mapLama[barangId]?.jumlah ?? 0;
    final baru = mapBaru[barangId]?.jumlah ?? 0;

    final selisih = baru - lama;

    // jika tidak ada perubahan, LEWATI
    if (selisih == 0) continue;

    final namaBarang =
        mapBaru[barangId]?.barangNama ?? mapLama[barangId]!.barangNama;

    await StokService.updateStok(
      barangId: barangId,
      operator: selisih, 
      namaBarang: namaBarang,
    );
  }
}

// static Future<void> editTransaksiMasuk({
//   required String supplierId,
//   required String transaksiId,
//   required String supplierNama,
//   required DateTime tanggalTransaksi,
//   required List<ItemTransaksi> itemsBaru,
// }) async {
//   final firestore = FirebaseFirestore.instance;
//   final transaksiRef =
//       firestore.collection('Transaksi').doc(transaksiId);

//   // Ambil item lama (boleh di luar transaction)
//   final itemsLamaSnap =
//       await transaksiRef.collection('Items').get();

//   final itemsLama = itemsLamaSnap.docs
//       .map((d) => ItemTransaksi.fromDocument(d))
//       .toList();

//   final Map<String, ItemTransaksi> mapLama = {
//     for (var i in itemsLama) i.barangId: i
//   };

//   final Map<String, ItemTransaksi> mapBaru = {
//     for (var i in itemsBaru) i.barangId: i
//   };

//   final semuaBarangId = {
//     ...mapLama.keys,
//     ...mapBaru.keys,
//   };

//   await firestore.runTransaction((tr) async {
//     // ===== READ STOK AWAL =====
//     final Map<String, int> stokAwal = {};

//     for (final barangId in semuaBarangId) {
//       final barangRef =
//           firestore.collection('Barang').doc(barangId);

//       final snap = await tr.get(barangRef);
//       if (!snap.exists) {
//         throw Exception('Barang tidak ditemukan');
//       }

//       final int stok = (snap['stok'] ?? 0) as int;
//       stokAwal[barangId] = stok;
//     }

//     // ===== VALIDASI (SEBENARNYA TIDAK WAJIB, TAPI AMAN) =====
//     for (final barangId in semuaBarangId) {
//       final lama = mapLama[barangId]?.jumlah ?? 0;
//       final baru = mapBaru[barangId]?.jumlah ?? 0;

//       final selisih = baru - lama;
//       final newStok = stokAwal[barangId]! + selisih;

//       if (newStok < 0) {
//         throw Exception('Stok tidak mencukupi');
//       }
//     }

//     // ===== UPDATE HEADER =====
//     tr.update(transaksiRef, {
//       'namaId': supplierId,
//       'nama': supplierNama,
//       'tanggalTransaksi': Timestamp.fromDate(
//         DateTime(
//           tanggalTransaksi.year,
//           tanggalTransaksi.month,
//           tanggalTransaksi.day,
//         ),
//       ),
//       'updatedAt': DateTime.now(),
//     });

//     // ===== HAPUS ITEM LAMA =====
//     for (final doc in itemsLamaSnap.docs) {
//       tr.delete(doc.reference);
//     }

//     // ===== SIMPAN ITEM BARU =====
//     for (final item in itemsBaru) {
//       tr.set(
//         transaksiRef.collection('Items').doc(),
//         item.toMap(),
//       );
//     }

//     // ===== UPDATE STOK =====
//     for (final barangId in semuaBarangId) {
//       final lama = mapLama[barangId]?.jumlah ?? 0;
//       final baru = mapBaru[barangId]?.jumlah ?? 0;

//       final selisih = baru - lama;
//       if (selisih == 0) continue;

//       final newStok = stokAwal[barangId]! + selisih;

//       tr.update(
//         firestore.collection('Barang').doc(barangId),
//         {
//           'stok': newStok,
//           'notifikasi': newStok <= 10,
//         },
//       );
//     }
//   });
// }


//   static Future<void> editTransaksiKeluar({
//     required String pelangganId,
//     required String transaksiId,
//     required String pelangganNama,
//     // required String tanggal,
//     required DateTime tanggalTransaksi,
//     required List<ItemTransaksi> itemsBaru,
//   }) async {
//     final firestore = FirebaseFirestore.instance;
//     final transaksiRef = firestore.collection('Transaksi').doc(transaksiId);

//     // Ambil item lama
//     final itemsLamaSnap = await transaksiRef.collection('Items').get();
//     final itemsLama =
//         itemsLamaSnap.docs.map((d) => ItemTransaksi.fromDocument(d)).toList();

//   //   await firestore.runTransaction((tr) async {
//   //     // update header transaksi
//   //     tr.update(transaksiRef, {
//   //       'namaId': pelangganId,
//   //       'nama': pelangganNama,
//   //       //'tanggal': tanggal,
//   //        'tanggalTransaksi': Timestamp.fromDate(
//   //       DateTime(
//   //         tanggalTransaksi.year,
//   //         tanggalTransaksi.month,
//   //         tanggalTransaksi.day,
//   //       ),
//   //     ),

//   //       'updatedAt': DateTime.now(),
//   //     });

//   //     // rollback stok lama (KELUAR → stok dikembalikan)
//   //     // for (final item in itemsLama) {
//   //     //   tr.update(
//   //     //     firestore.collection('Barang').doc(item.barangId),
//   //     //     {'stok': FieldValue.increment(item.jumlah)}, // + lama
//   //     //   );
//   //     // }

//   //     // hapus item lama
//   //     for (final doc in itemsLamaSnap.docs) {
//   //       tr.delete(doc.reference);
//   //     }

//   //     // simpan item baru + apply stok baru
//   //     for (final item in itemsBaru) {
//   //       tr.set(transaksiRef.collection('Items').doc(), item.toMap()
//   //       );

//   //       // tr.update(
//   //       //   firestore.collection('Barang').doc(item.barangId),
//   //       //   {'stok': FieldValue.increment(-item.jumlah)}, // - baru
//   //       // );
//   //       // for (final item in itemsLama) {
//   //       //   await StokService.updateStok(
//   //       //     barangId: item.barangId,
//   //       //     operator: item.jumlah,
//   //       //     namaBarang: item.barangNama,
//   //       //   );
//   //       // }

//   //       // for (final item in itemsBaru) {
//   //       //   await StokService.updateStok(
//   //       //     barangId: item.barangId,
//   //       //     operator: -item.jumlah,
//   //       //     namaBarang: item.barangNama,
//   //       //   );
//   //       // }
//   //     }
//   //   });

//   //   final Map<String, ItemTransaksi> mapLama = {
//   //   for (var i in itemsLama) i.barangId: i
//   // };

//   // final Map<String, ItemTransaksi> mapBaru = {
//   //   for (var i in itemsBaru) i.barangId: i
//   // };

//   // final semuaBarangId = {
//   //   ...mapLama.keys,
//   //   ...mapBaru.keys,
//   // };

//   // for (final barangId in semuaBarangId) {
//   //   final lama = mapLama[barangId]?.jumlah ?? 0;
//   //   final baru = mapBaru[barangId]?.jumlah ?? 0;

//   //   final selisih = baru - lama;

//   //   // jika tidak ada perubahan, LEWATI
//   //   if (selisih == 0) continue;

//   //   final namaBarang =
//   //       mapBaru[barangId]?.barangNama ?? mapLama[barangId]!.barangNama;

//   //   await StokService.updateStok(
//   //     barangId: barangId,
//   //     operator: -selisih, // KELUAR → stok berkurang
//   //     namaBarang: namaBarang,
//   //   );
//   // }
//   final Map<String, ItemTransaksi> mapLama = {
//     for (var i in itemsLama) i.barangId: i
//   };

//   final Map<String, ItemTransaksi> mapBaru = {
//     for (var i in itemsBaru) i.barangId: i
//   };

//   final semuaBarangId = {
//     ...mapLama.keys,
//     ...mapBaru.keys,
//   };
//   await firestore.runTransaction((tr) async {
//   // update header transaksi
//   tr.update(transaksiRef, {
//     'namaId': pelangganId,
//     'nama': pelangganNama,
//     'tanggalTransaksi': Timestamp.fromDate(
//       DateTime(
//         tanggalTransaksi.year,
//         tanggalTransaksi.month,
//         tanggalTransaksi.day,
//       ),
//     ),
//     'updatedAt': DateTime.now(),
//   });

//   // hapus item lama
//   for (final doc in itemsLamaSnap.docs) {
//     tr.delete(doc.reference);
//   }

//   // simpan item baru
//   for (final item in itemsBaru) {
//     tr.set(transaksiRef.collection('Items').doc(), item.toMap());
//   }

//   // 🔥 UPDATE STOK + VALIDASI DI SINI
//   for (final barangId in semuaBarangId) {
//     final lama = mapLama[barangId]?.jumlah ?? 0;
//     final baru = mapBaru[barangId]?.jumlah ?? 0;
//     final selisih = baru - lama;

//     if (selisih == 0) continue;

//     final barangRef =
//         firestore.collection('Barang').doc(barangId);

//     final snap = await tr.get(barangRef);
//     final stok = (snap['stok'] ?? 0) as int;

//     final newStok = stok - selisih;

//     if (newStok < 0) {
//       throw Exception('Stok tidak mencukupi');
//     }

//     tr.update(barangRef, {
//       'stok': newStok,
//       'notifikasi': newStok <= 10,
//     });
//   }
// });

//   }

static Future<void> editTransaksiKeluar({
  required String pelangganId,
  required String transaksiId,
  required String pelangganNama,
  required DateTime tanggalTransaksi,
  required List<ItemTransaksi> itemsBaru,
}) async {
  final firestore = FirebaseFirestore.instance;
  final transaksiRef =
      firestore.collection('Transaksi').doc(transaksiId);

  // Ambil item lama (di luar transaction boleh)
  final itemsLamaSnap =
      await transaksiRef.collection('Items').get();

  final itemsLama = itemsLamaSnap.docs
      .map((d) => ItemTransaksi.fromDocument(d))
      .toList();

  final Map<String, ItemTransaksi> mapLama = {
    for (var i in itemsLama) i.barangId: i
  };

  final Map<String, ItemTransaksi> mapBaru = {
    for (var i in itemsBaru) i.barangId: i
  };

  final semuaBarangId = {
    ...mapLama.keys,
    ...mapBaru.keys,
  };

  await firestore.runTransaction((tr) async {
    
    // READ SEMUA STOK DULU
    final Map<String, int> stokAwal = {};

    for (final barangId in semuaBarangId) {
      final barangRef =
          firestore.collection('Barang').doc(barangId);

      final snap = await tr.get(barangRef);

      if (!snap.exists) {
        throw Exception('Barang tidak ditemukan');
      }

      final data = snap.data()!;
      final stokRaw = data['stok'] ?? 0;
      final int stok = stokRaw is int
          ? stokRaw
          : (stokRaw as num).toInt();

      stokAwal[barangId] = stok;
    }

    
    //VALIDASI STOK
    for (final barangId in semuaBarangId) {
      final lama = mapLama[barangId]?.jumlah ?? 0;
      final baru = mapBaru[barangId]?.jumlah ?? 0;

      final selisih = baru - lama;
      if (selisih == 0) continue;

      final newStok = stokAwal[barangId]! - selisih;

      if (newStok < 0) {
        throw Exception(
          'Stok tidak mencukupi',
        );
      }
    }

    //WRITE (SETELAH SEMUA READ)
    // update header
    tr.update(transaksiRef, {
      'namaId': pelangganId,
      'nama': pelangganNama,
      'tanggalTransaksi': Timestamp.fromDate(
        DateTime(
          tanggalTransaksi.year,
          tanggalTransaksi.month,
          tanggalTransaksi.day,
        ),
      ),
      'updatedAt': DateTime.now(),
    });

    // hapus item lama
    for (final doc in itemsLamaSnap.docs) {
      tr.delete(doc.reference);
    }

    // simpan item baru
    for (final item in itemsBaru) {
      tr.set(
        transaksiRef.collection('Items').doc(),
        item.toMap(),
      );
    }

    // update stok
    for (final barangId in semuaBarangId) {
      final lama = mapLama[barangId]?.jumlah ?? 0;
      final baru = mapBaru[barangId]?.jumlah ?? 0;

      final selisih = baru - lama;
      if (selisih == 0) continue;

      tr.update(
        firestore.collection('Barang').doc(barangId),
        {
          'stok': stokAwal[barangId]! - selisih,
          'notifikasi': (stokAwal[barangId]! - selisih) <= 10,
        },
      );
    }
  });
}


  static Future<void> deleteTransaksi({
    required String transaksiId,
    required JenisTransaksi jenisTransaksi, // "masuk" atau "keluar"
  }) async {
    final firestore = FirebaseFirestore.instance;
    final transaksiRef = firestore.collection('Transaksi').doc(transaksiId);

    // final transaksiDoc = await transaksiRef.collection("Items").get();
    // Ambil semua item transaksi
    //final itemsSnapshot =await tr.get(transaksiDoc);

    final itemsSnap = await transaksiRef.collection('Items').get();
    final items =
        itemsSnap.docs.map((d) => ItemTransaksi.fromDocument(d)).toList();

    await firestore.runTransaction((tr) async {
      for (final itemDoc in itemsSnap.docs) {
        final data = itemDoc.data();

      //   final String barangId = data['barangId'];
      //   final int jumlah = data['jumlah'];

      //   final barangRef = firestore.collection('Barang').doc(barangId);

      //   // Rollback stok
      //   if (jenisTransaksi == JenisTransaksi.masuk) {
      //     // Barang masuk → stok dikurangi
      //     tr.update(barangRef, {'stok': FieldValue.increment(-jumlah)});

      //     //tr.update(barangRef, )
      //   } else {
      //     // Barang keluar → stok ditambah
      //     tr.update(barangRef, {'stok': FieldValue.increment(jumlah)});
      //   }
      //   // Hapus item
      //   tr.delete(itemDoc.reference);
      // }
      // // Hapus transaksi utama
      // tr.delete(transaksiRef);
      // //await FirebaseFirestore.instance.collection('Transaksi').doc(transaksiId).delete();
      // //await FirebaseFirestore.instance.collection('Transaksi').doc(transaksiId).collection('Items').doc(transaksiId).delete();

      // for (final itemDoc in transaksiDoc.docs) {
      //   await StokService.checkAndNotify(
      //     barangId: itemDoc.data()['barangId'],
      //     namaBarang: itemDoc.data()['barangNama'],
      //   );

      tr.delete(itemDoc.reference);
      }
      tr.delete(transaksiRef);
    });

    for(final item in items) {
      await StokService.updateStok(
         barangId: item.barangId,
         operator: jenisTransaksi == JenisTransaksi.masuk ? -item.jumlah : item.jumlah,
        namaBarang: item.barangNama,
      );
    }
  }
}