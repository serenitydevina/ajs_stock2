import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/model/itemTransaksi.dart';
import 'package:ajs_stock2/services/transaksi_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TambahTransaksiMasukScreen extends StatefulWidget {
  const TambahTransaksiMasukScreen({super.key});

  @override
  State<TambahTransaksiMasukScreen> createState() =>
      _TambahTransaksiMasukScreenState();
}

class _TambahTransaksiMasukScreenState
    extends State<TambahTransaksiMasukScreen> {
  final TextEditingController _searchSupplierController =
      TextEditingController();
  final TextEditingController _searchBarangController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();

  DateTime? selectedTanggalTransaksi;

  List<Map<String, dynamic>> supplierList = [];
  List<Map<String, dynamic>> barangList = [];
  List<ItemTransaksi> items = [];

  bool showSupplierList = false;
  bool showBarangList = false;

  String? selectedSupplierNama;
  String? selectedSupplierId;
  String? selectedBarangId;
  String? selectedBarangNama;
  String? selectedBrand;
  int jumlahBarang = 0;
  List<String> selectedSupplierBrands = [];

  Map<String, String> brandMap = {};
  bool brandLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBrand();
  }

  Future<void> _loadBrand() async {
    final brandSnapshot =
        await FirebaseFirestore.instance.collection('Brand').get();

    if (!mounted) return;

    setState(() {
      brandMap = {for (var doc in brandSnapshot.docs) doc.id: doc['nama']};
      brandLoaded = true;
    });
  }

  // String generateKode() {
  //   final now = DateTime.now();
  //   return "TR-${now.year}${now.month}${now.day}";
  // }

  //   Future<String> generateKode(JenisTransaksi jenis) async {
  //   final ref = FirebaseFirestore.instance
  //       .collection('Counters')
  //       .doc('transaksi');

  //   return FirebaseFirestore.instance.runTransaction((tr) async {
  //     final snap = await tr.get(ref);
  //     final lastMasuk = (snap.data()?['lastMasuk'] ?? 0) as int;
  //     final next = lastMasuk + 1;

  //     tr.set(ref, {'lastMasuk': next}, SetOptions(merge: true));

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
      setState(() {
        selectedTanggalTransaksi = picked;
        _dateController.text = picked.toString().split(" ")[0];
      });
    }
  }

  void tambahItem() {
    if (selectedBarangId == null || jumlahBarang <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('barang dan jumlah harus diinput')),
      );
      return;
    }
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
  }

  Future<void> tambahTransaksiMasuk({required JenisTransaksi jenis}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    if (selectedSupplierNama == null ||
        items.isEmpty ||
        _dateController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua field harus diisi')));
      return;
    }

    // final firestore = FirebaseFirestore.instance;
    // //final batch = firestore.batch();
    // final transaksiRef = firestore.collection('Transaksi').doc();
    // final kodeTransaksi = await generateKode(jenis);
    // await firestore.runTransaction((tr) async{
    // tr.set(transaksiRef, {
    //   'kode': kodeTransaksi,
    //   'nama': selectedSupplier,
    //   'jenisTransaksi': JenisTransaksi.masuk.name,
    //   'tanggal': _dateController.text,
    //   'createdAt': DateTime.now(),
    //   'userId': uid,
    // });

    // for (var item in items) {
    //   tr.set(
    //     transaksiRef.collection('Items').doc(),
    //     item.toMap(),
    //   );

    //   tr.update(
    //     firestore.collection('Barang').doc(item.barangId),
    //     {'stok': FieldValue.increment(item.jumlah)
    //     },
    //   );
    // }

    // // await batch.commit();
    // });
    if (items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Item tidak boleh kosong')));
      return;
    }

    try {
      await TransaksiService.TambahTransaksiMasuk(
        supplierId: selectedSupplierId!,
        supplierNama: selectedSupplierNama!,
        items: items,
        tanggalTransaksi: selectedTanggalTransaksi!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi Barang Masuk berhasil ditambahkan'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi Barang Masuk gagal ditambahkan'),
        ),
      );
    }

    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Transaksi Barang Masuk berhasil ditambahkan')),
    //   );
    //   Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(253, 240, 213, 1.0),
        title: const Text('Barang Masuk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //Barang
            // StreamBuilder<QuerySnapshot>(
            //   stream:
            //       FirebaseFirestore.instance.collection('Barang').snapshots(),
            //   builder: (context, snapshot) {
            //     if (!snapshot.hasData) {
            //       return const CircularProgressIndicator();
            //     }

            //     final data =
            //         snapshot.data!.docs
            //             .map(
            //               (e) => {
            //                 'id': e.id,
            //                 'nama': e['nama'],
            //                 'brand': e['brandId'],
            //                 'brandNama' : e['brandNama'],
            //               },
            //             )
            //             .toList();

            //     return Column(
            //       children: [
            //         TextField(
            //           controller: _searchBarangController,
            //           decoration: const InputDecoration(
            //             labelText: 'Cari Barang',
            //             border: OutlineInputBorder(),
            //           ),
            //           onChanged: (value) {
            //             setState(() {
            //               showBarangList = true;
            //               barangList =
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
            //         if (showBarangList)
            //           SizedBox(
            //             height: 150,
            //             child: ListView.builder(
            //               itemCount: barangList.length,
            //               itemBuilder: (context, index) {
            //                 final barang = barangList[index];
            //                 return ListTile(
            //                   title: Text(barang['nama']),
            //                   subtitle: Text(barang['brandNama']),
            //                   onTap: () {
            //                     setState(() {
            //                       selectedBarangId = barang['id'];
            //                       selectedBarangNama = barang['nama'];
            //                       selectedBrand = barang['brand'];
            //                       _searchBarangController.text = barang['nama'];
            //                       showBarangList = false;

            //                       selectedSupplierNama = null;
            //                       selectedSupplierId = null;
            //                       _searchSupplierController.clear();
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

            // const SizedBox(height: 8),

            // Row(
            //   children: [
            //     Expanded(
            //       child: TextField(
            //         controller: _jumlahController,
            //         keyboardType: TextInputType.number,
            //         decoration: const InputDecoration(
            //           labelText: 'Jumlah',
            //           border: OutlineInputBorder(),
            //         ),
            //         onChanged: (value) {
            //           jumlahBarang = int.tryParse(value) ?? 0;
            //         },
            //       ),
            //     ),
            //     const SizedBox(width: 8),
            //     ElevatedButton(
            //       onPressed: tambahItem,
            //       child: const Text('+ Tambah'),
            //       style: ElevatedButton.styleFrom(
            //         backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
            //         foregroundColor: Colors.white,
            //       ),
            //     ),
            //   ],
            // ),

            // const SizedBox(height: 12),

            // ...items.map(
            //   (item) => ListTile(
            //     title: Text(item.barangNama),
            //     subtitle: Text('Jumlah: ${item.jumlah}'),
            //     trailing: IconButton(
            //       icon: const Icon(Icons.delete),
            //       onPressed: () {
            //         setState(() => items.remove(item));
            //       },
            //     ),
            //   ),
            // ),

            //const Divider(),
            TextField(
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Tanggal',
                border: OutlineInputBorder(),
              ),
              onTap: pilihTanggal,
            ),

            const SizedBox(height: 20),

            /// SUPPLIER
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('Supplier')
                      //.where('brandId', arrayContains: selectedBrand)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final data =
                    snapshot.data!.docs
                        .map(
                          (e) => {
                            'id': e.id,
                            'nama': e['nama'],
                            'brandId': List<String>.from(e['brandId']),
                            'brandNama': List<String>.from(
                              (e['brandId'] as List).map(
                                (id) => brandMap[id] ?? id,
                              ),
                            ),
                          },
                        )
                        .toList();

                return Column(
                  children: [
                    TextField(
                      controller: _searchSupplierController,
                      decoration: const InputDecoration(
                        labelText: 'Cari Supplier',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          showSupplierList = true;
                          supplierList =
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
                    if (showSupplierList)
                      SizedBox(
                        height: 150,
                        child: ListView.builder(
                          itemCount: supplierList.length,
                          itemBuilder: (context, index) {
                            final supplier = supplierList[index];
                            return ListTile(
                              title: Text(supplier['nama']),
                              subtitle: Text(supplier['brandNama'].join(', ')),
                              onTap: () {
                                setState(() {
                                  selectedSupplierId = supplier['id'];
                                  selectedSupplierNama = supplier['nama'];
                                  selectedSupplierBrands = List<String>.from(
                                    supplier['brandId'],
                                  );
                                  if (selectedSupplierBrands.length == 1) {
                                    selectedBrand =
                                        selectedSupplierBrands.first;
                                  } else {
                                    selectedBrand = null; // tunggu user pilih
                                  }

                                  _searchSupplierController.text =
                                      supplier['nama'];
                                  showSupplierList = false;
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
            if(selectedSupplierBrands.isEmpty)
              const TextField(
                enabled: false, 
                decoration: InputDecoration(labelText: 'Pilih Supplier terlebih dahulu'
                ),
              )
              else
            StreamBuilder<QuerySnapshot>(
              stream: 
                  FirebaseFirestore.instance
                      .collection('Barang')
                      .where('brandId', whereIn: selectedSupplierBrands)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final data =
                    snapshot.data!.docs
                        .map(
                          (e) => {
                            'id': e.id,
                            'nama': e['nama'],
                            'brand': e['brandId'],
                            'brandNama': e['brandNama'],
                          },
                        )
                        .toList();

                return Column(
                  children: [
                    TextField(
                      enabled: true,
                      controller: _searchBarangController,
                      decoration: InputDecoration(
                        labelText: selectedSupplierBrands.isEmpty ? 'Pilih Supplier terlebih dahulu' :
                        'Cari Barang',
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
                              subtitle: Text(barang['brandNama']),
                              onTap: () {
                                setState(() {
                                  selectedBarangId = barang['id'];
                                  selectedBarangNama = barang['nama'];
                                  selectedBrand = barang['brand'];
                                  _searchBarangController.text = barang['nama'];
                                  showBarangList = false;

                                  // selectedSupplierNama = null;
                                  // selectedSupplierId = null;
                                  // _searchSupplierController.clear();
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
                    backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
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
                    () => tambahTransaksiMasuk(jenis: JenisTransaksi.masuk),
                child: const Text('Tambah Transaksi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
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
