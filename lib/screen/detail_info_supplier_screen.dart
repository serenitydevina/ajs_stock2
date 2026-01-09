import 'package:ajs_stock2/model/supplier.dart';
import 'package:ajs_stock2/screen/editSupplier_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DetailInfoSupplierScreen extends StatefulWidget {
  final Supplier supplier;
  final String role;
  const DetailInfoSupplierScreen({super.key, required this.supplier, required this.role});

  @override
  State<DetailInfoSupplierScreen> createState() => _DetailInfoSupplierScreenState();
}

class _DetailInfoSupplierScreenState extends State<DetailInfoSupplierScreen> {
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
              'Apakah anda yakin ingin menghapus supplier ini?',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, true);
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Supplier berhasil dihapus')));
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
          title: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('Supplier')
                .doc(widget.supplier.id)
                .snapshots(), 
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data == null || !snapshot.data!.exists) {
    return Text("Loading...");
  }

            final data = snapshot.data!.data() as Map<String, dynamic>;
              return Text(data['nama'] ?? '');
            }),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          leading: IconButton
          (onPressed: () {
            Navigator.pop(context);
            },
            icon: Icon(Icons.arrow_back, color: Colors.black,),
            ),
        ),
        body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('Supplier')
              .doc(widget.supplier.id)
              .snapshots(),
          builder: (context, snapshot) {
            if(!snapshot.hasData) {
              return CircularProgressIndicator();
            }
            if (!snapshot.data!.exists) {
    // Jika data sudah dihapus → langsung tutup halaman
    Future.microtask(() {
      if (Navigator.canPop(context)) Navigator.pop(context);
    });
    return SizedBox();
  }
//            if (!snapshot.hasData || snapshot.data!.data() == null) {
//   return Center(child: Text("Data tidak ditemukan"));
// }

            final data = snapshot.data!.data()!;
            final nama = (data['nama'] ?? '-') as String;
            final brandId = List<String>.from(data['brandId'] ?? []);
            final alamat = (data['alamat'] ?? '-') as String;
            final telp = (data['telp'] ?? '-') as String;
            final pembuat = (data['uid'] ?? '-') as String;
  return SingleChildScrollView(
  child: Column(
    children: [
      Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(Icons.account_circle, size: 200, color: Colors.black),
        ),
      ),

      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text('Supplier Dari : ',textAlign: TextAlign.center, style: TextStyle(fontSize: 40, color: Colors.black ),),
      ),

      Padding(
        padding: const EdgeInsets.all(8.0),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('Brand')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return Text("Loading...");
            //final data = snapshot.data!.data() as Map<String, dynamic>;
              final allBrands = snapshot.data!.docs;
             // Ambil hanya brand yang ID-nya ada di brandId supplier
          final supplierBrands = allBrands.where((brandDoc) {
            return brandId.contains(brandDoc.id);
          }).toList();

          if (supplierBrands.isEmpty) {
            return Text(
              "Tidak ada Brand",
              style: TextStyle(fontSize: 30, color: Colors.black),
            );
          }

            return Text(
              supplierBrands.map((brandDoc) => brandDoc['nama']).join(', ') ?? '-',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black, fontSize: 40),
            );
          },
        ),
      ),
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: Text('Alamat : ',textAlign: TextAlign.center, style: TextStyle(color: Colors.black, fontSize: 32),),
            ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(alamat,textAlign: TextAlign.center, style: TextStyle(color: Colors.black, fontSize: 32),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text('No Telepon : ',textAlign: TextAlign.center, style: TextStyle(color: Colors.black, fontSize: 32),),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
              
                child: Text(telp, textAlign: TextAlign.center ,
                style: TextStyle(color: Colors.black, fontSize: 32),),
              ),
              SizedBox(height: 8),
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
          
              SizedBox(height: 8), 
              Visibility(
            visible: widget.role == "pimpinan" || widget.role == "admin",
            child: ElevatedButton(
              onPressed: () async{
          await Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditSupplierScreen(supplier: widget.supplier)));
          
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
          SizedBox(height: 8),
          Visibility(
            visible: widget.role == "pimpinan" || widget.role == "admin",
            child: ElevatedButton(
              onPressed: () async{
          // await FirebaseFirestore.instance.collection('Supplier').doc(widget.supplier.id).delete();
        final confirm = await _deleteDialog();
                      if (confirm == true) {
                        await FirebaseFirestore.instance
                            .collection('Supplier')
                            .doc(widget.supplier.id)
                            .delete();
                        //Navigator.pop(context);
                      }
                      if(!mounted) return;
          
          //Navigator.pop(context);
          
          // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Supplier berhasil dihapus')));
              },
              child: Text(
          'Hapus Supplier',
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
          },
        ),
    );
  }
}