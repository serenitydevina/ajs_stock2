import 'package:ajs_stock2/model/itemTransaksi.dart';
import 'package:ajs_stock2/model/transaksi.dart';
import 'package:ajs_stock2/services/transaksi_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EdittransaksimasukScreen extends StatefulWidget {
  final Transaksi transaksi;
  const EdittransaksimasukScreen({super.key, required this.transaksi});

  @override
  State<EdittransaksimasukScreen> createState() => _EdittransaksiScreenState();
}

class _EdittransaksiScreenState extends State<EdittransaksimasukScreen> {
  @override
  void initState() {
    super.initState();
    _loadBrand();
    _loadData();

  }

  final TextEditingController _searchBarangController = TextEditingController();
  final TextEditingController _searchSupplierController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();

  List<Map<String, dynamic>> supplierList = [];
  List<Map<String, dynamic>> barangList = [];
  List<ItemTransaksi> items = [];

  DateTime? selectedTanggalTransaksi;

  bool showSupplierList = false;
  bool showBarangList = false;

  String? selectedSupplierNama;
  String? selectedSupplierId;
  String? selectedBarangId;
  String? selectedBarangNama;
  String? selectedBrand;
  int jumlahBarang = 0;
  bool isLoading = true;
   Map<String, String> brandMap = {};
  bool brandLoaded = false;
    List<String> selectedSupplierBrands = [];


  Future<void> _loadData() async {
    final Transaksisnapshot =
        await FirebaseFirestore.instance
            .collection('Transaksi')
            .doc(widget.transaksi.id)
            .get();

    final Itemsnapshot =
        await FirebaseFirestore.instance
            .collection('Transaksi')
            .doc(widget.transaksi.id)
            .collection('Items')
            //.where('transaksiId', isEqualTo: widget.transaksi.id)
            .get();

    items =
        Itemsnapshot.docs
            .map((doc) => ItemTransaksi.fromDocument(doc))
            .toList();

    final Set<String> brand = {};
    for (var item in items) {
      final barangSnapshot = await FirebaseFirestore.instance.collection('Barang').doc(item.barangId).get();

      brand.add(barangSnapshot['brandId']);
    }
    //supplierList = supplierSet.map((supplierId) => {'id': supplierId}).toList();

    // _searchSupplierController.text = widget.transaksi.nama;
    // _dateController.text = widget.transaksi.tanggal;
    final supplierId = Transaksisnapshot['namaId'];

  // AMBIL BRAND DARI SUPPLIER
  final supplierSnap = await FirebaseFirestore.instance
      .collection('Supplier')
      .doc(supplierId)
      .get();

      final ts = Transaksisnapshot['tanggalTransaksi'] as Timestamp;

    if (!mounted) return;
    setState(() {
      selectedSupplierId = Transaksisnapshot['namaId'] ?? '';
      selectedSupplierNama = Transaksisnapshot['nama'] ?? '';
      selectedTanggalTransaksi = ts.toDate();
      selectedBrand = brand.isNotEmpty ? brand.first : '';
       selectedSupplierBrands =
        List<String>.from(supplierSnap['brandId']);
      _searchSupplierController.text = selectedSupplierNama!;
      _dateController.text = selectedTanggalTransaksi!.toString().split(' ')[0];
      //_searchBarangController.text = Transaksisnapshot['barangId'] ?? '';
      
      isLoading = false;
    });
  }

  Future<void> _loadBrand() async {
  final brandSnapshot =
      await FirebaseFirestore.instance.collection('Brand').get();

  if (!mounted) return;

  setState(() {
    brandMap = {
      for (var doc in brandSnapshot.docs) doc.id: doc['nama']
    };
    brandLoaded = true;
  });
}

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
        const SnackBar(content: Text('barang dan jumlah harus diinput')),
      );
      return;
    }
    if (selectedBarangId == null) return;
    final index = items.indexWhere((item) => item.barangId == selectedBarangId);
     setState(() {
 if (index !=-1 ){
            items[index] = ItemTransaksi(
              barangId: items[index].barangId,
              barangNama: items[index].barangNama,
              jumlah: items[index].jumlah+jumlahBarang
            );
        }else{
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

  Future<void> _updateData() async {
    // final firestore = FirebaseFirestore.instance;
    // final transaksiRef = firestore
    //     .collection('Transaksi')
    //     .doc(widget.transaksi.id);
    // //final transaksiDoc = await transaksiRef.collection("Items").get();
    // final itemRef =
    //     await firestore
    //         .collection('Transaksi')
    //         .doc(widget.transaksi.id)
    //         .collection('Items')
    //         .get();
    // final itemLama =
    //     itemRef.docs.map((doc) => ItemTransaksi.fromDocument(doc)).toList();
    // await firestore.runTransaction((tr) async {
    //   //final itemLama = await tr.get(transaksiRef.collection('Items'));

    //   for (var item in itemLama) {
    //     tr.update(firestore.collection('Barang').doc(item.barangId), {
    //       'stok': FieldValue.increment(-item.jumlah),
    //     });
    //   }
    //   for (final doc in itemRef.docs) {
    //     tr.delete(doc.reference);
    //   }

    //   tr.update(transaksiRef, {
    //     'nama': selectedSupplier,
    //     'tanggal': _dateController.text,
    //   });
    //   for (var item in items) {
    //     tr.set(
    //       firestore
    //           .collection('Transaksi')
    //           .doc(widget.transaksi.id)
    //           .collection('Items')
    //           .doc(),
    //       item.toMap(),
    //     );

    //     tr.update(firestore.collection('Barang').doc(item.barangId), {
    //       'stok': FieldValue.increment(item.jumlah),
    //     });
    //   }
    // });

    if (items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Item tidak boleh kosong')));
      return;
    }
    try{
    await TransaksiService.editTransaksiMasuk(
      supplierId: selectedSupplierId!,
      transaksiId: widget.transaksi.id, 
      supplierNama: selectedSupplierNama!, 
      tanggalTransaksi: selectedTanggalTransaksi!, 
      //itemsLama: items, 
      itemsBaru: items, 
      );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi Barang Masuk berhasil diperbarui')),
    );
    Navigator.pop(context);
    //await transaksiRef.update({'supplierId': selectedSupplier, 'tanggal': _dateController.text});
  } catch (e) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Transaksi Barang Masuk gagal diperbarui')
    )
    );
  }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Color.fromRGBO(253, 240, 213, 1.0), title: const Text(' Edit Barang Masuk'),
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

            const SizedBox(height: 20),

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
                        .map((e) => {
                          'id': e.id, 
                          'nama': e['nama'],
                          'brandId': List<String>.from(e['brandId']),
                            'brandNama': List<String>.from(
                              (e['brandId'] as List).map(
                                (id) => brandMap[id] ?? id,
                              ),
                            ),
                          })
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
                                  _searchSupplierController.text =
                                      supplier['nama'];
                                      
                                      selectedSupplierBrands = List<String>.from(
                                    supplier['brandId'],
                                  );
                                  if (selectedSupplierBrands.length == 1) {
                                    selectedBrand =
                                        selectedSupplierBrands.first;
                                  } else {
                                    selectedBrand = null; // tunggu user pilih
                                  }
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
            if (selectedSupplierBrands.isEmpty)
              const TextField(
                enabled: false,
                decoration: InputDecoration(
                  labelText: 'Pilih Supplier terlebih dahulu',
                ),
              )
            else

            /// BARANG 
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('Barang').where('brandId', whereIn: selectedSupplierBrands).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final data =
                    snapshot.data!.docs
                        .map((e) => {
                          'id': e.id, 
                          'nama': e['nama'],
                          'brand': e['brandId'],
                          'brandNama' : e['brandNama'],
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
                              subtitle: Text(barang['brandNama']),
                              onTap: () {
                                setState(() {
                                  selectedBarangId = barang['id'];
                                  selectedBarangNama = barang['nama'];
                                  selectedBrand = barang['brand'];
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

            // SUPPLIER 
            // StreamBuilder<QuerySnapshot>(
            //   stream:
            //       FirebaseFirestore.instance.collection('Supplier').where('brandId', arrayContains: selectedBrand).snapshots(),
            //   builder: (context, snapshot) {
            //     if (!snapshot.hasData) {
            //       return const CircularProgressIndicator();
            //     }

            //     final data =
            //         snapshot.data!.docs
            //             .map((e) => {
            //               'id': e.id, 
            //               'nama': e['nama'],
            //               'brandId': List<String>.from(e['brandId']),
            //                 'brandNama': List<String>.from(
            //                   (e['brandId'] as List).map(
            //                     (id) => brandMap[id] ?? id,
            //                   ),
            //                 ),
            //               })
            //             .toList();

            //     return Column(
            //       children: [
            //         TextField(
            //           controller: _searchSupplierController,
            //           decoration: const InputDecoration(
            //             labelText: 'Cari Supplier',
            //             border: OutlineInputBorder(),
            //           ),
            //           onChanged: (value) {
            //             setState(() {
            //               showSupplierList = true;
            //               supplierList =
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
            //         if (showSupplierList)
            //           SizedBox(
            //             height: 150,
            //             child: ListView.builder(
            //               itemCount: supplierList.length,
            //               itemBuilder: (context, index) {
            //                 final supplier = supplierList[index];
            //                 return ListTile(
            //                   title: Text(supplier['nama']),
            //                   subtitle: Text(supplier['brandNama'].join(', ')),
            //                   onTap: () {
            //                     setState(() {
            //                       selectedSupplierId = supplier['id'];
            //                       selectedSupplierNama = supplier['nama'];
            //                       _searchSupplierController.text =
            //                           supplier['nama'];
            //                       showSupplierList = false;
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
                onPressed: () => _updateData(),
                child: const Text('Simpan Transaksi'),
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
