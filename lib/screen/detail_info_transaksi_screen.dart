import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/model/itemTransaksi.dart';
import 'package:ajs_stock2/model/transaksi.dart';
import 'package:ajs_stock2/screen/editTransaksiKeluar_screen.dart';
import 'package:ajs_stock2/screen/editTransaksiMasuk_screen.dart';
import 'package:ajs_stock2/services/transaksi_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DetailInfoTransaksiScreen extends StatefulWidget {
  final String role;
  final Transaksi transaksi;
  //final ItemTransaksi itemTransaksi;
  const DetailInfoTransaksiScreen({
    super.key,
    required this.transaksi,
    required this.role,
  });

  @override
  State<DetailInfoTransaksiScreen> createState() =>
      _DetailInfoTransaksiScreenState();
}

class _DetailInfoTransaksiScreenState extends State<DetailInfoTransaksiScreen> {
  Future<void> deleteTransaksi({
    required String transaksiId,
    required JenisTransaksi jenisTransaksi, // "masuk" atau "keluar"
  }) async {
    // final firestore = FirebaseFirestore.instance;
    // final transaksiRef = firestore.collection('Transaksi').doc(transaksiId);

    // final transaksiDoc = await transaksiRef.collection("Items").get();
    // // Ambil semua item transaksi
    // //final itemsSnapshot =await tr.get(transaksiDoc);

    // await firestore.runTransaction((tr) async {
    //   for (final itemDoc in transaksiDoc.docs) {
    //     final data = itemDoc.data();

    //     final String barangId = data['barangId'];
    //     final int jumlah = data['jumlah'];

    //     final barangRef = firestore.collection('Barang').doc(barangId);

    //     // Rollback stok
    //     if (jenisTransaksi == JenisTransaksi.masuk) {
    //       // Barang masuk → stok dikurangi
    //       tr.update(barangRef, {'stok': FieldValue.increment(-jumlah)});

    //       //tr.update(barangRef, )
    //     } else {
    //       // Barang keluar → stok ditambah
    //       tr.update(barangRef, {'stok': FieldValue.increment(jumlah)});
    //     }
    //     // Hapus item
    //     tr.delete(itemDoc.reference);
    //   }
    //   // Hapus transaksi utama
    //   tr.delete(transaksiRef);
    //   await FirebaseFirestore.instance.collection('Transaksi').doc(transaksiId).delete();
    //   await FirebaseFirestore.instance.collection('Transaksi').doc(transaksiId).collection('Items').doc(transaksiId).delete();

    // });
  }

  Future<bool> _deleteDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
            title: Text('Konfirmasi', style: TextStyle(color: Colors.white)),
            content: Text(
              'Apakah anda yakin ingin menghapus transaksi ini?',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Hapus', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
    // if (confirm == true) {
    //   await FirebaseFirestore.instance
    //       .collection('Pelanggan')
    //       .doc(widget.pelanggan.id)
    //       .delete();
    //   Navigator.pop(context);
    // }
    return confirm ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        //title: const Text('Detail Info Transaksi'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: Colors.black),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance
                .collection('Transaksi')
                .doc(widget.transaksi.id)
                .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.data!.exists) {
            Future.microtask(() {
              if (Navigator.canPop(context)) Navigator.pop(context);
            });
            return SizedBox();
          }
          final data = snapshot.data!.data()!;
          final kode = data['kode'] ?? '-';
          final nama = data['nama'] ?? '-';
          //final tanggal = data['tanggalTransaksi'] ?? '-';
          String tanggal = '-';

          if (data['tanggalTransaksi'] != null &&
              data['tanggalTransaksi'] is Timestamp) {
            final Timestamp ts = data['tanggalTransaksi'];
            final DateTime dt = ts.toDate();
            tanggal = DateFormat('yyyy-MM-dd').format(dt);
          }
          final jenisTransaksi = data['jenisTransaksi'] ?? '-';
          final pembuat = data['userId'] ?? "-";
          //final uid = FirebaseAuth.instance.currentUser!.uid;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      kode,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 25,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    "Jenis Transaksi: Barang ${jenisTransaksi}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      //decoration: TextDecoration.underline,
                      //decorationThickness: 2.0,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    "Tanggal : ${tanggal}",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    jenisTransaksi == "masuk"
                        ? "Nama Supplier : ${nama}"
                        : "Nama Pelanggan : ${nama}",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Items : ",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),

                StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance
                          .collection('Transaksi')
                          .doc(widget.transaksi.id)
                          .collection('Items')
                          .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || snapshot.data == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final data = snapshot.data!.docs;
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final item = data[index].data() as Map<String, dynamic>;
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child:
                          // Text("${item['jumlah']} ${item['barangNama']}"),
                          Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: Text("${item['barangNama']}"),
                              ),
                              // SizedBox(width: 2,),
                              //Text('------'),
                              SizedBox(width: 8),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  "${item['jumlah']} buah",
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 2, left: 8),
                    child: StreamBuilder<DocumentSnapshot>(
                      stream:
                          pembuat == '-' || pembuat.isEmpty
                              ? null
                              : FirebaseFirestore.instance
                                  .collection("Users")
                                  .doc(pembuat)
                                  .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData ||
                            snapshot.data == null ||
                            !snapshot.data!.exists) {
                          return
                          // const Center(
                          //   child: CircularProgressIndicator(),
                          // );
                          Text(
                            "Pembuat : -",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          );
                        }
                        // final data =
                        //     snapshot.data!.data() as Map<String, dynamic>;
                        final data =
                            snapshot.data!.data() as Map<String, dynamic>;
                        final namaUser = data['userName'] ?? '-';
                        return Text(
                          "Pembuat : ${namaUser}",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Visibility(
                      visible:
                          widget.role == 'pimpinan' || widget.role == 'admin',
                      child: ElevatedButton(
                        onPressed:
                            () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                        JenisTransaksi.masuk ==
                                                widget.transaksi.jenisTransaksi
                                            ? EdittransaksimasukScreen(
                                              transaksi: widget.transaksi,
                                            )
                                            : EdittransaksikeluarScreen(
                                              transaksi: widget.transaksi,
                                            ),
                              ),
                            ),
                        child: Text(
                          'Edit Transaksi',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromRGBO(0, 48, 73, 1.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 50,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Center(
                //   child: Padding(
                //     padding: const EdgeInsets.all(8.0),
                //     child: ElevatedButton(
                //       onPressed: () async {
                //         try {
                //           // await deleteTransaksi(
                //           //   transaksiId: widget.transaksi.id,
                //           //   jenisTransaksi: widget.transaksi.jenisTransaksi,
                //           // );
                //           final confirm = await _deleteDialog();
                //           if (!confirm) return;

                //           // Tampilkan snackbar SEBELUM delete
                //           if (mounted) {
                //             ScaffoldMessenger.of(context).showSnackBar(
                //               const SnackBar(
                //                 content: Text('Transaksi berhasil dihapus'),
                //               ),
                //             );
                //           }

                //          // if (confirm == true) {
                //             await TransaksiService.deleteTransaksi(
                //               transaksiId: widget.transaksi.id,
                //               jenisTransaksi: widget.transaksi.jenisTransaksi,
                //             );
                //             // await FirebaseFirestore.instance.collection('Transaksi').doc(widget.transaksi.id).delete();
                //             await FirebaseFirestore.instance
                //                 .collection('Transaksi')
                //                 .doc(widget.transaksi.id)
                //                 .collection('Items')
                //                 .doc(widget.transaksi.id)
                //                 .delete();
                //           //}
                //           //if (!mounted) return;
                //           //   await TransaksiService.deleteTransaksi(
                //           //     transaksiId: widget.transaksi.id,
                //           //     jenisTransaksi: widget.transaksi.jenisTransaksi,
                //           //   );
                //           //  // await FirebaseFirestore.instance.collection('Transaksi').doc(widget.transaksi.id).delete();
                //           // await FirebaseFirestore.instance.collection('Transaksi').doc(widget.transaksi.id).collection('Items').doc(widget.transaksi.id).delete();

                //           //if (mounted) {
                //           // ScaffoldMessenger.of(context).showSnackBar(
                //           //   const SnackBar(
                //           //     content: Text('Transaksi berhasil dihapus'),
                //           //   ),
                //           // );
                //           // Navigator.pop(context);
                //           // }
                //         } catch (e) {
                //           ScaffoldMessenger.of(context).showSnackBar(
                //             SnackBar(
                //               content: Text('Gagal menghapus transaksi: $e'),
                //             ),
                //           );
                //         }
                //       },
                //       child: Text(
                //         'Hapus Transaksi',
                //         style: TextStyle(color: Colors.white),
                //       ),
                //       style: ElevatedButton.styleFrom(
                //         backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                //         shape: RoundedRectangleBorder(
                //           borderRadius: BorderRadius.circular(50),
                //         ),
                //         padding: const EdgeInsets.symmetric(
                //           horizontal: 50,
                //           vertical: 16,
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          );
        },
      ),
    );
  }
}
