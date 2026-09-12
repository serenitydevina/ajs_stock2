import 'dart:convert';

import 'package:ajs_stock2/model/barang.dart';
import 'package:ajs_stock2/model/brand.dart';
import 'package:ajs_stock2/screen/detailBarang_screen.dart';
import 'package:ajs_stock2/screen/editBrand_screen.dart';
import 'package:ajs_stock2/screen/full_image_screen.dart';
import 'package:ajs_stock2/screen/tambahBarang_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class DetailBrandScreen extends StatefulWidget {
  final Brand brand;
  final String role;
  const DetailBrandScreen({super.key, required this.brand, required this.role});

  @override
  State<DetailBrandScreen> createState() => _DetailbrandScreenState();
}

class _DetailbrandScreenState extends State<DetailBrandScreen> {
  late Brand brandData;

  @override
  void initState() {
    super.initState();
    brandData = widget.brand;
    if(widget.role.trim() == 'pimpinan' || widget.role.trim() == 'admin'){
     WidgetsBinding.instance.addPostFrameCallback((_) => _showInfoDialog());
    }
  }

  void _showInfoDialog(){
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: AlertDialog(
          title: Text('Informasi', textAlign: TextAlign.center,),
          titleTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Righteous', fontSize: 30, ),
          content: SingleChildScrollView(
            child: Text("Tombol di ujung kiri halaman ini untuk menonaktifkan brand yang dipilih (brand tidak dapat digunakan) dengan cara klik tombol tersebut.\n"
            "Jika warna merah, artinya brand masih aktif.\n"
            "Jika warna abu-abu, artinya brand tidak aktif.",
            textAlign: TextAlign.justify, style: TextStyle(color: Colors.white),
            ),
          ),
          backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
        .collection('Brand')
        .doc(widget.brand.id)
        .snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return Text("Loading...");
      }
      final data = snapshot.data!.data()  as Map<String, dynamic>; 
      //final nama =  (data['nama'] ?? '') ;
      return Text(data['nama'] ?? '');
    },
  ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
            }, 
            icon: Icon(Icons.arrow_back, color: Colors.black,)
            ),
        actions: [

          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('Brand').doc(widget.brand.id).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return SizedBox();
              }
              final data = snapshot.data!.data() as Map<String, dynamic>;
              final bool isActive = data['isActive'] ?? true;
              return Visibility(
                visible :widget.role == "pimpinan" || widget.role == "admin",
                 child: Switch(
                  value: isActive, 
                  onChanged: (value) async {
                    await FirebaseFirestore.instance.collection('Brand').doc(widget.brand.id).update({'isActive': value});
                  },
                  activeColor: Color.fromRGBO(193, 18, 31, 1.0),
                  inactiveTrackColor: Colors.grey,
                  ),
            );
            }
          )],
      ),
      body: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
        .collection('Barang')
        .where('brandId', isEqualTo: widget.brand.id)
        .orderBy('nama', descending: false)
        .snapshots(),
      builder: (context, snapshot){
        if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Terjadi error:\n${snapshot.error}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 16,
            ),
          ),
        ),
      );
    }
        if(!snapshot.hasData){
          return Center(child: CircularProgressIndicator());
        }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'Data Kosong',
                style: TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            );
          }
          final barangList = snapshot.data!.docs.map((doc){
            final data = doc.data() as Map<String, dynamic>;
            DateTime createdAt;
          if (data['createdAt'] is Timestamp) {
            createdAt = (data['createdAt'] as Timestamp).toDate();
              } else {
            createdAt = data['createdAt'];
            }
            return Barang(
              id: doc.id, 
              nama: data["nama"], 
              brandId: data["brandId"], 
              brandNama: data["brandNama"],
              kategori: data["kategori"], 
              harga: data["harga"], 
              stok: data["stok"] as int, 
              gambarUrl: data["gambarUrl"], 
              lokasi: data["lokasi"], 
              deskripsi: data["deskripsi"], 
              createdAt: createdAt
              );
          }).toList();
        return ListView.builder(
          itemCount: barangList.length,
          itemBuilder: (context, index){
            final barang = barangList[index];
            return Card(
                      color: Color.fromRGBO(193, 18, 31, 1.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      // margin: EdgeInsets.all(4),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      DetailBarangScreen(barang: barang, role: widget.role),
                            ),
                          );
                        },
                        child: SizedBox(
                          //height: 80, 
                          child: Row(
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: 80,
                                  maxHeight: 90,
                                  maxWidth: 110,
                                ),
                                child: GestureDetector(
                                  child: AspectRatio(
                                    aspectRatio: 1/1,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(10),
                                      ),
                                      child:
                                          barang.gambarUrl.isNotEmpty
                                              ? Image.memory(
                                                base64Decode(barang.gambarUrl),
                                                // width: 80,
                                                // height: 90,
                                                fit: BoxFit.cover,
                                              )
                                              : Image.asset(
                                                'assets/logo CV AJS.jpg',
                                                // width: 80,
                                                // height: 80,
                                                fit: BoxFit.cover,
                                              ),
                                    ),
                                  ),
                                  onTap: (){
                                                  Navigator.push(context, MaterialPageRoute(builder: (context){
                                                    return FullImageScreen(imageBase64: barang.gambarUrl
                                                    );
                                                  },
                                                  ),
                                                  );
                                                },
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        barang.nama,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      StreamBuilder<DocumentSnapshot>(
                                        stream:
                                            FirebaseFirestore.instance
                                                .collection('Brand')
                                                .doc(barang.brandId)
                                                .snapshots(),
                                        builder: (context, snapshot) {
                                          if (!snapshot.hasData) {
                                            return Text(
                                              "Loading...",
                                              style: TextStyle(
                                                color: Colors.white70,
                                              ),
                                            );
                                          }
                                          final data =
                                              snapshot.data!.data()
                                                  as Map<String, dynamic>;

                                          return Text(
                                            "${data['nama']} / ${barang.kategori}",
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                           // maxLines: 1,
                                            //overflow: TextOverflow.ellipsis,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text("Stok", style: TextStyle(color: Colors.white, fontSize: 20),
                                    ),
                                    Text(barang.stok.toString(), style: TextStyle(color: Colors.white, fontSize: 20),
                                    ),
                                  ],
                                ),
                                ),
                            ],
                            
                          ),
                        ),
                      ),
                    );
          }
          );
      },
      ),
       floatingActionButton: widget.role == "pimpinan" ||widget.role == "admin"
    ? FloatingActionButton(
      onPressed:(){
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditBrandScreen(brand: brandData,)));
    }, 
    child: Icon(Icons.edit),
    foregroundColor: Colors.white,
    backgroundColor: Color.fromRGBO(120, 0, 0, 1.0),
    shape: CircleBorder(),
     ) : null,
      );
   
  }
  SpeedDial buildSpeedDial() {
    return SpeedDial(
      icon: Icons.settings,
      activeIcon: Icons.close,
      backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
      foregroundColor: Colors.white,
      //activeBackgroundColor: Colors.red,
      //activeForegroundColor: Colors.white,
      //buttonSize: 56,
      visible: true,
      //closeManually: false,
      curve: Curves.bounceInOut,
      overlayColor: Colors.white,
      overlayOpacity: 0.8,
      //onOpen: () => print('OPENING DIAL'),
      //onClose: () => print('DIAL CLOSED'),
      //tooltip: 'Speed Dial',
      //heroTag: 'speed-dial-hero-tag',
      //elevation: 8.0,
      //shape: CircleBorder(),
      children: [
        SpeedDialChild(
          child: Icon(Icons.inbox, color: Colors.white,),
          backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
          labelBackgroundColor:  Color.fromRGBO(193, 18, 31, 1.0),
          label: 'Tambah Barang',
          labelStyle: TextStyle(fontSize: 18.0,color: Colors.white),
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => TambahBarangScreen()));
          },
        ),
        SpeedDialChild(
          child: Icon(Icons.edit, color: Colors.white,),
          backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
          labelBackgroundColor:  Color.fromRGBO(193, 18, 31, 1.0),
          label: 'Edit Brand',
          labelStyle: TextStyle(fontSize: 18.0, color: Colors.white),
          onTap: (){
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditBrandScreen(brand: brandData)));
          },
        )
      ]
    );
  }
}