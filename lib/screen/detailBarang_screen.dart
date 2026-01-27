import 'dart:convert';

import 'package:ajs_stock2/model/barang.dart';
import 'package:ajs_stock2/screen/editBarang_screen.dart';
import 'package:ajs_stock2/screen/full_image_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DetailBarangScreen extends StatefulWidget {
  final String role;
  final Barang barang;
  const DetailBarangScreen({super.key, required this.barang, required this.role});

  @override
  State<DetailBarangScreen> createState() => _DetailbarangScreenState();
}

class _DetailbarangScreenState extends State<DetailBarangScreen> {

  @override 
  void initState() {
    super.initState();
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
              'Apakah anda yakin ingin menghapus barang ini?',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                onPressed: () {Navigator.pop(context, true);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Barang berhasil dihapus')));
                },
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
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: 
          () {
            Navigator.pop(context);
          } ,
          icon: Icon(Icons.arrow_back, color: Colors.black,),
          ),
      //  actions: [
      //    Visibility(
      //     visible :widget.role == "pimpinan" || widget.role == "admin",
      //      child: IconButton(onPressed: (){
      //       Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditBarangScreen(barang: widget.barang)));
      //      }, icon: Icon(Icons.edit, color: Colors.black,) 
      //      ),
      //    )
      //  ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
        .collection('Barang')
        .doc(widget.barang.id)
        .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data == null) {
    return Center(child: CircularProgressIndicator());
  }

  if (!snapshot.data!.exists) {
    // Jika data sudah dihapus → langsung tutup halaman
    Future.microtask(() {
      if (Navigator.canPop(context)) Navigator.pop(context);
    });
    return SizedBox();
  }

  final data = snapshot.data!.data()!;
  final nama = data['nama'] ?? '-';
  final brandId = data['brandId'] ?? '-';
  final kategori = data['kategori'] ?? '-';
  final harga = data['harga'] ?? '-';
  final lokasi = data['lokasi'] ?? '-';
  final stok = data['stok'] ?? '0';
  final deskripsi = data['deskripsi'] ?? '-';
  final gambarUrl = data['gambarUrl'] ?? '-';
  final pembuat = data['userId'] ?? "-";
          return SingleChildScrollView(
            child: Column(
              children: [
              GestureDetector(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: gambarUrl.isNotEmpty
                  ? Image.memory(
                    base64Decode(gambarUrl),
                    width: 303,
                    height: 217,
                    fit: BoxFit.cover,
                  )
                  : Image.asset(
                    'assets/logo CV AJS.jpg',
                    width: 200,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
                onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context){
                    return FullImageScreen(imageBase64: gambarUrl
                    );
                  },
                  ),
                  );
                },
              ),
              const SizedBox(height: 10,),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(nama, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
                          const SizedBox(height: 10,),
                          StreamBuilder<DocumentSnapshot>(
                            stream: 
                            FirebaseFirestore.instance
                            .collection('Brand')
                            .doc(widget.barang.brandId)
                            .snapshots(), 
                            builder: (context, snapshot){
                              if (!snapshot.hasData || snapshot.data == null || !snapshot.data!.exists) {
                                return Text("Loading...");
                              }
                              final data = snapshot.data!.data() as Map<String, dynamic>;
                              return Text("${data['nama']} / ${kategori}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              );
                            }
                            ),
                            const SizedBox(height: 10),
                            Text('Harga = Rp. ${harga}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),),
                            //const SizedBox(height: 10),
                            //Text('Stok = ${widget.barang.stok}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),),
                            const SizedBox(height: 10),
                            Text('Lokasi = ${lokasi}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),),
                            const SizedBox(height: 10),
                            Text('Deskripsi :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),),
                            const SizedBox(height: 5),
                            Text(deskripsi, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),),
                        ],
                      ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 10, top: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('Stok', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
                            ),
                            const SizedBox(height: 5),
                            Text(stok.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 36),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10,),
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
                        if (!snapshot.hasData || snapshot.data == null|| !snapshot.data!.exists) {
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
                        final namaUser = data['userName']??'-';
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
               Visibility(
                visible: widget.role == 'pimpinan' || widget.role == 'admin' ,
                 child: ElevatedButton(
                   onPressed: () async{
                           await Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditBarangScreen(barang: widget.barang)));
                           
                   },
                   child: Text(
                           'Edit Informasi',
                           style: TextStyle(color: Colors.white),
                   ),
                   style: ElevatedButton.styleFrom(
                           backgroundColor: Color.fromRGBO(0, 48, 73, 1.0),
                           shape: RoundedRectangleBorder(
                     borderRadius: BorderRadius.circular(50),
                            ),
                 padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                           ),
                   ),
               ),
          SizedBox(height: 10,),
               Visibility(
                visible: widget.role == 'pimpinan' || widget.role == 'admin' ,
                 child: ElevatedButton(
                   onPressed: () async{
                          // await FirebaseFirestore.instance.collection('Barang').doc(widget.barang.id).delete();
                           final confirm = await _deleteDialog();
                           if (confirm == true) {
                             await FirebaseFirestore.instance
                                 .collection('Barang')
                                 .doc(widget.barang.id)
                                 .delete();
                             //Navigator.pop(context);
                           }
                           if(!mounted) return;
                           //Navigator.pop(context);
                           
                          //  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Barang berhasil dihapus')));
                   },
                   child: Text(
                           'Hapus Barang',
                           style: TextStyle(color: Colors.white),
                   ),
                   style: ElevatedButton.styleFrom(
                           backgroundColor:  Color.fromRGBO(193, 18, 31, 1.0),
                           shape: RoundedRectangleBorder(
                     borderRadius: BorderRadius.circular(50),
                            ),
                 padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                           ),
                   ),
               ),
            ],
            
            ),
          
          );
        }
      ),
    );
  }
}