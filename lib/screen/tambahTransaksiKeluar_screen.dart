import 'package:ajs_stock2/model/barang.dart';
import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/model/itemTransaksi.dart';
import 'package:ajs_stock2/services/transaksi_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TambahtransaksikeluarScreen extends StatefulWidget {
  const TambahtransaksikeluarScreen({super.key});

  @override
  State<TambahtransaksikeluarScreen> createState() =>
      _TambahtransaksikeluarScreenState();
}

class _TambahtransaksikeluarScreenState
    extends State<TambahtransaksikeluarScreen> {
  final TextEditingController _searchPelangganController =
      TextEditingController();
  final TextEditingController _searchBarangController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();

    DateTime? selectedTanggalTransaksi;

  List<Map<String, dynamic>> PelangganList = [];
  List<Map<String, dynamic>> barangList = [];
  List<ItemTransaksi> items = [];

  bool showPelangganList = false;
  bool showBarangList = false;

  String? selectedPelanggan;
  String? selectedPelangganId;
  String? selectedBarangId;
  String? selectedBarangNama;
  int jumlahBarang = 0;
  
  

  @override
  void initState() {
    super.initState();
  }

  // String generateKode() {
  //   final now = DateTime.now();
  //   return "TR-${now.year}${now.month}${now.day}";
  // }

  // Future<String> generateKode(JenisTransaksi jenis) async {
  //   final ref = FirebaseFirestore.instance
  //       .collection('Counters')
  //       .doc('transaksi');

  //   return FirebaseFirestore.instance.runTransaction((tr) async {
  //     final snap = await tr.get(ref);
  //     final lastKeluar = (snap.data()?['lastKeluar'] ?? 0) as int;
  //     final next = lastKeluar + 1;

  //     tr.set(ref, {'lastKeluar': next}, SetOptions(merge: true));

  //     final now = DateTime.now();
  //     final tanggal =
  //         '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

  //     return '${jenis.kode}-$tanggal-${next.toString()}';
  //   });
  // }

  Future<void> pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
       selectedTanggalTransaksi = picked;
      _dateController.text = picked.toString().split(" ")[0];
    }
  }

 

  void tambahItem() {
    if (selectedBarangId == null || jumlahBarang <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barang dan jumlah harus diinput')),
      );
      return;
    }
    //return;
    if (selectedBarangId == null) return;
    final index = items.indexWhere((item) => item.barangId == selectedBarangId);
    setState(() {
      if (index != -1) {
        items[index] = ItemTransaksi(
          barangId: items[index].barangId,
          barangNama: items[index].barangNama,
          jumlah: items[index].jumlah + jumlahBarang,
        );
      } else {
        items.add(
          ItemTransaksi(
            //id: ,
            barangId: selectedBarangId!,
            barangNama: selectedBarangNama!,
            jumlah: jumlahBarang,
          ),
        );
      }
      _jumlahController.clear();
      selectedBarangId = null;
      selectedBarangNama = null;
      _searchBarangController.clear();
      jumlahBarang = 0;
    });

    // if(totalJumlah > stokBarangTerpilih) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Stok barang ini tidak cukup')),
    //   );
    // }

  }

  Future<void> tambahTransaksiKeluar({required JenisTransaksi jenis}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    if (selectedPelanggan == null ||
        items.isEmpty ||
        _dateController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua field harus diisi')));
      return;
    }

    //final firestore = FirebaseFirestore.instance;
    //final kodeTransaksi = await generateKode(jenis);
    try {
      // await firestore.runTransaction((transaction) async {
      //   final transaksiRef = firestore.collection('Transaksi').doc();
      //   final Map<String, int> stokawal = {};

      //   for (final item in items) {
      //     final barangRef = firestore.collection('Barang').doc(item.barangId);
      //     final barangSnap = await transaction.get(barangRef);

      //     if (!barangSnap.exists) {
      //       throw Exception('Barang ${item.barangId} tidak ditemukan');
      //     }

      //     stokawal[item.barangId] = barangSnap['stok'] as int;
      //   }

      //   for (var item in items) {
      //     // final barangRef = firestore.collection('Barang').doc(item.barangId);
      //     // final barangSnap = await transaction.get(barangRef);

      //     // final stok = stokawal['stok'] as int;

      //     final stokRaw = stokawal[item.barangId];

      //     final int stok =
      //         stokRaw is int ? stokRaw : int.tryParse(stokRaw.toString()) ?? 0;

      //     if (stok < item.jumlah) {
      //       throw Exception('Stok ${item.barangNama} tidak mencukupi');
      //     }
      //   }

      //   transaction.set(transaksiRef, {
      //     'kode': kodeTransaksi,
      //     'nama': selectedPelanggan,
      //     'jenisTransaksi': JenisTransaksi.keluar.name,
      //     'tanggal': _dateController.text,
      //     'createdAt': DateTime.now(),
      //     'userId': uid,
      //   });
      //   for (final item in items) {
      //     final barangRef = firestore.collection('Barang').doc(item.barangId);
      //     //final barangSnap = await transaction.get(barangRef);
      //     transaction.update(barangRef, {
      //       'stok': stokawal[item.barangId]! - item.jumlah,
      //     });

      //     transaction.set(transaksiRef.collection('Items').doc(), item.toMap());
      //   }
      // });

      // await TransaksiService.tambahTransaksiKeluar(
      //   pelanggan: selectedPelanggan!,
      //   items: items,
      //   tanggal: _dateController.text,
      // );
      if (items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Item tidak boleh kosong')));
      return;
    }

      await TransaksiService.tambahTransaksiKeluar(
        pelangganId: selectedPelangganId!,
        pelangganNama: selectedPelanggan!,
        items: items,
        tanggalTransaksi: selectedTanggalTransaksi!,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi Barang Keluar berhasil ditambahkan'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    // final batch = firestore.batch();
    // final transaksiRef = firestore.collection('Transaksi').doc();

    // batch.set(transaksiRef, {
    //   'kode': generateKode(),
    //   'nama': selectedPelanggan,
    //   'jenisTransaksi': JenisTransaksi.keluar.name,
    //   'tanggal': _dateController.text,
    //   'createdAt': DateTime.now(),
    //   'userId': uid,
    // });

    // for (var item in items) {
    //   batch.set(
    //     transaksiRef.collection('Items').doc(),
    //     item.toMap(),
    //   );

    //   batch.update(
    //     firestore.collection('Barang').doc(item.barangId),
    //     {'stok': FieldValue.increment(-item.jumlah)},
    //   );
    // }

    // await batch.commit();

    // ScaffoldMessenger.of(context).showSnackBar(
    //   const SnackBar(content: Text('Transaksi berhasil ditambahkan')),
    // );
    // Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor:Color.fromRGBO(253, 240, 213, 1.0),
        title: const Text('Barang Keluar')
        ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             TextField(
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Tanggal',
                border: OutlineInputBorder(),
              ),
              onTap: pilihTanggal,
            ),
            const SizedBox(height: 16),
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('Pelanggan')
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final data =
                    snapshot.data!.docs
                        .map((e) => {
                          'id': e.id, 
                          'nama': e['nama'],
                          'asal': e['asal'],
                          })
                        .toList();

                return Column(
                  children: [
                    TextField(
                      controller: _searchPelangganController,
                      decoration: const InputDecoration(
                        labelText: 'Cari Pelanggan',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          showPelangganList = true;
                          PelangganList =
                              data
                                  .where(
                                    (e) => e['nama'].toLowerCase().contains(
                                      value.toLowerCase(),
                                    ),
                                  )
                                  .toList();
                        });
                      },
                    ),
                    if (showPelangganList)
                      SizedBox(
                        height: 150,
                        child: ListView.builder(
                          itemCount: PelangganList.length,
                          itemBuilder: (context, index) {
                            final pelanggan = PelangganList[index];
                            return ListTile(
                              title: Text(pelanggan['nama']),
                              subtitle: Text(pelanggan['asal']),
                              onTap: () {
                                setState(() {
                                  selectedPelangganId = pelanggan['id'];
                                  selectedPelanggan = pelanggan['nama'];
                                  _searchPelangganController.text =
                                      pelanggan['nama'];
                                  showPelangganList = false;
                                });
                              },
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
             const SizedBox(height: 16),
            /// ================= BARANG =================
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('Barang').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final data =
                    snapshot.data!.docs
                        .map((e) => {
                          'id': e.id, 
                          'nama': e['nama'],
                          'brand': e['brandNama'],
                          //'asal': e['asal'],
                          })
                        .toList();

                return Column(
                  children: [
                    TextField(
                      controller: _searchBarangController,
                      decoration: const InputDecoration(
                        labelText: 'Cari Barang',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          showBarangList = true;
                          barangList =
                              data
                                  .where(
                                    (e) => e['nama'].toLowerCase().contains(
                                      value.toLowerCase(),
                                    ),
                                  )
                                  .toList();
                        });
                      },
                    ),
                    if (showBarangList)
                      SizedBox(
                        height: 150,
                        child: ListView.builder(
                          itemCount: barangList.length,
                          itemBuilder: (context, index) {
                            final barang = barangList[index];
                            return ListTile(
                              title: Text(barang['nama']),
                              subtitle: Text(barang['brand']),
                              onTap: () {
                                setState(() {
                                  selectedBarangId = barang['id'];
                                  selectedBarangNama = barang['nama'];
                                  _searchBarangController.text = barang['nama'];
                                  showBarangList = false;
                                });
                              },
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _jumlahController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      jumlahBarang = int.tryParse(value) ?? 0;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: tambahItem,
                  child: const Text('+ Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:  Color.fromRGBO(193, 18, 31, 1.0),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            ...items.map(
              (item) => ListTile(
                title: Text(item.barangNama),
                subtitle: Text('Jumlah: ${item.jumlah}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    setState(() => items.remove(item));
                  },
                ),
              ),
            ),

           const Divider(),

            /// Pelanggan
            // StreamBuilder<QuerySnapshot>(
            //   stream:
            //       FirebaseFirestore.instance
            //           .collection('Pelanggan')
            //           .snapshots(),
            //   builder: (context, snapshot) {
            //     if (!snapshot.hasData) {
            //       return const CircularProgressIndicator();
            //     }

            //     final data =
            //         snapshot.data!.docs
            //             .map((e) => {
            //               'id': e.id, 
            //               'nama': e['nama'],
            //               'asal': e['asal'],
            //               })
            //             .toList();

            //     return Column(
            //       children: [
            //         TextField(
            //           controller: _searchPelangganController,
            //           decoration: const InputDecoration(
            //             labelText: 'Cari Pelanggan',
            //             border: OutlineInputBorder(),
            //           ),
            //           onChanged: (value) {
            //             setState(() {
            //               showPelangganList = true;
            //               PelangganList =
            //                   data
            //                       .where(
            //                         (e) => e['nama'].toLowerCase().contains(
            //                           value.toLowerCase(),
            //                         ),
            //                       )
            //                       .toList();
            //             });
            //           },
            //         ),
            //         if (showPelangganList)
            //           SizedBox(
            //             height: 150,
            //             child: ListView.builder(
            //               itemCount: PelangganList.length,
            //               itemBuilder: (context, index) {
            //                 final pelanggan = PelangganList[index];
            //                 return ListTile(
            //                   title: Text(pelanggan['nama']),
            //                   subtitle: Text(pelanggan['asal']),
            //                   onTap: () {
            //                     setState(() {
            //                       selectedPelangganId = pelanggan['id'];
            //                       selectedPelanggan = pelanggan['nama'];
            //                       _searchPelangganController.text =
            //                           pelanggan['nama'];
            //                       showPelangganList = false;
            //                     });
            //                   },
            //                 );
            //               },
            //             ),
            //           ),
            //       ],
            //     );
            //   },
            // ),

            // const SizedBox(height: 16),

            // TextField(
            //   controller: _dateController,
            //   readOnly: true,
            //   decoration: const InputDecoration(
            //     labelText: 'Tanggal',
            //     border: OutlineInputBorder(),
            //   ),
            //   onTap: pilihTanggal,
            // ),

            // const SizedBox(height: 20),

            Center(
              child: ElevatedButton(
                onPressed:
                    () => tambahTransaksiKeluar(jenis: JenisTransaksi.keluar),
                child: const Text('Tambah Transaksi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:  Color.fromRGBO(193, 18, 31, 1.0),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
