import 'package:ajs_stock2/model/itemTransaksi.dart';
import 'package:ajs_stock2/model/transaksi.dart';
import 'package:ajs_stock2/services/transaksi_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EdittransaksikeluarScreen extends StatefulWidget {

  final Transaksi transaksi;
  const EdittransaksikeluarScreen({super.key, required this.transaksi});

  @override
  State<EdittransaksikeluarScreen> createState() => _EdittransaksikeluarScreenState();
}

class _EdittransaksikeluarScreenState extends State<EdittransaksikeluarScreen> {
  final TextEditingController _searchPelangganController =TextEditingController();
  final TextEditingController _searchBarangController =TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();

  List<Map<String, dynamic>> PelangganList = [];
  List<Map<String, dynamic>> barangList = [];
  List<ItemTransaksi> items = [];

  bool showPelangganList = false;
  bool showBarangList = false;

  DateTime? selectedTanggalTransaksi;

  String? selectedPelanggan;
  String? selectedPelangganId;
  String? selectedBarangId;
  String? selectedBarangNama;
  int jumlahBarang = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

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

    // _searchSupplierController.text = widget.transaksi.nama;
    // _dateController.text = widget.transaksi.tanggal;
final ts = Transaksisnapshot['tanggalTransaksi'] as Timestamp;

    if (!mounted) return;
    setState(() {
      selectedPelangganId = Transaksisnapshot['namaId'];
       selectedPelanggan = Transaksisnapshot['nama'] ?? '';
      selectedTanggalTransaksi = ts.toDate();
      _searchPelangganController.text = selectedPelanggan!;
      _dateController.text = selectedTanggalTransaksi!.toString().split(' ')[0];

      //_searchBarangController.text = Transaksisnapshot['barangId'] ?? '';
     
      isLoading = false;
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
    //       'stok': FieldValue.increment(item.jumlah),
    //     });
    //   }
    //   for (final doc in itemRef.docs) {
    //     tr.delete(doc.reference);
    //   }

    //   tr.update(transaksiRef, {
    //     'nama': selectedPelanggan,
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
    //       'stok': FieldValue.increment(-item.jumlah),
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
    await TransaksiService.editTransaksiKeluar(
      pelangganId: selectedPelangganId!,
      transaksiId: widget.transaksi.id, 
      pelangganNama: selectedPelanggan!, 
      tanggalTransaksi: selectedTanggalTransaksi!, 
      itemsBaru: items
      );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi Barang Keluar berhasil diperbarui')),
    );
    Navigator.pop(context);
    //await transaksiRef.update({'supplierId': selectedSupplier, 'tanggal': _dateController.text});
  } catch(e){
   final message = e.toString().replaceFirst('Exception: ', '');

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
  }
   }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
 appBar: AppBar(
        title: const Text(' Edit Barang Keluar'),
        backgroundColor: Color.fromRGBO(253, 240, 213, 1.0), 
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
              stream: FirebaseFirestore.instance
                  .collection('Pelanggan')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final data = snapshot.data!.docs
                    .map((e) => {
                          'id': e.id,
                          'nama': e['nama'],
                          'asal':e['asal'],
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
                          PelangganList = data
                              .where((e) => e['nama']
                                  .toLowerCase()
                                  .contains(value.toLowerCase()))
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

                final data = snapshot.data!.docs
                    .map((e) => {
                          'id': e.id,
                          'nama': e['nama'],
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
                          barangList = data
                              .where((e) => e['nama']
                                  .toLowerCase()
                                  .contains(value.toLowerCase()))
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
                                  _searchBarangController.text =
                                      barang['nama'];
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
            //   stream: FirebaseFirestore.instance
            //       .collection('Pelanggan')
            //       .snapshots(),
            //   builder: (context, snapshot) {
            //     if (!snapshot.hasData) {
            //       return const CircularProgressIndicator();
            //     }

            //     final data = snapshot.data!.docs
            //         .map((e) => {
            //               'id': e.id,
            //               'nama': e['nama'],
            //               'asal':e['asal'],
            //             })
            //         .toList();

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
            //               PelangganList = data
            //                   .where((e) => e['nama']
            //                       .toLowerCase()
            //                       .contains(value.toLowerCase()))
            //                   .toList();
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