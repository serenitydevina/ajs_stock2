import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/model/brand.dart';
import 'package:ajs_stock2/screen/detailBrand_screen.dart';
import 'package:ajs_stock2/screen/detailPelanggan_screen.dart';
import 'package:ajs_stock2/screen/detailSupplier_screen.dart';
import 'package:ajs_stock2/screen/detailTransaksi_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final String role;
  const HomeScreen({super.key, required this.role});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final user = FirebaseAuth.instance.currentUser;
  String name = '';
  String userRole = '';
  //File? _image;
  String gambarUrl = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadUserData();
  }

  Future<void> loadUserData() async {
    if (user != null) {
      final doc =
          await FirebaseFirestore.instance
              .collection('Users')
              .doc(user!.uid)
              .get();

      if (!mounted) return;
      final data = doc.data();
      if (data != null) {
        setState(() {
          gambarUrl = data['gambarUrl'] ?? '';
          name = data['userName'] ?? 'Anonim';
          userRole = data['role'] ?? widget.role;
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  if (state == AppLifecycleState.resumed) {
    setState(() {});
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(50.0),
              child: Container(
                //width: double.infinity,
                width: MediaQuery.of(context).size.width * 0.90,
                //height: 180,
                //margin: EdgeInsets.all(8),
                padding: EdgeInsets.all(20),
                //alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Color.fromRGBO(102, 155, 188, 1.0),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),

                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat Datang!',
                        style: TextStyle(
                          fontFamily: 'Righteous',
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 13),
                      Row(
                        children: [
                          // Padding(
                          //   padding: const EdgeInsets.all(8.0),
                          //   child: Text(widget.role, style: TextStyle(fontFamily: 'Righteous', fontSize: 20, fontWeight: FontWeight.bold),),
                          // ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: 8.0,
                                right: 2.0,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child:
                                    gambarUrl.isNotEmpty
                                        ? Image.memory(
                                          base64Decode(gambarUrl),
                                          //width: 100,
                                          width:
                                              MediaQuery.of(
                                                context,
                                              ).size.width *
                                              0.22,
                                          //height: 100,
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.width *
                                              0.22,
                                          fit: BoxFit.cover,
                                        ) //Gambar tersimpan di firestore
                                        : Image.asset(
                                          'assets/logo CV AJS.jpg',
                                          //width: 100,
                                          width:
                                              MediaQuery.of(
                                                context,
                                              ).size.width *
                                              0.22,
                                          //height: 100,
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.width *
                                              0.22,
                                          fit: BoxFit.cover,
                                        ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  name,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Righteous',
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  userRole == 'staffGudang'
                                      ? 'Staff Gudang'
                                      : userRole,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Righteous',
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 4),
            Row(
              //crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Flexible(
                  child: SizedBox(
                    //height: 55,
                    height: MediaQuery.of(context).size.height * 0.07,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    DetailpelangganScreen(role: widget.role),
                          ),
                        );
                        // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => DetailpelangganScreen()));
                      },
                      icon: Icon(Icons.person),
                      label: Text('Pelanggan', overflow: TextOverflow.ellipsis,),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 3,
                        iconSize: 20,
                        iconColor: Colors.white,
                        //padding: EdgeInsets.symmetric(horizontal: 8),
                        textStyle: TextStyle(
                          fontFamily: 'Righteous',
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                //SizedBox(width: 4),
                Flexible(
                  child: SizedBox(
                    //height: 55,
                    height: MediaQuery.of(context).size.height * 0.07,
                  
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    DetailSupplierScreen(role: widget.role),
                          ),
                        );
                        // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => DetailpelangganScreen()));
                      },
                      icon: Icon(Icons.person),
                      label: Text('Supplier', overflow: TextOverflow.ellipsis,),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 3,
                        iconSize: 20,
                        iconColor: Colors.white,
                        //padding: EdgeInsets.symmetric(horizontal: 8),
                        textStyle: TextStyle(
                          fontFamily: 'Righteous',
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: SizedBox(
                //height: 55,
                height: MediaQuery.of(context).size.height * 0.07,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                DetailTransaksiScreen(role: widget.role),
                      ),
                    );
                    // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => DetailpelangganScreen()));
                  },
                  icon: Icon(Icons.archive),
                  label: Text('Transaksi', overflow: TextOverflow.ellipsis,),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 3,
                    iconSize: 20,
                    iconColor: Colors.white,
                    //padding: EdgeInsets.symmetric(horizontal: 8),
                    textStyle: TextStyle(fontFamily: 'Righteous', fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.role.toLowerCase() == 'pimpinan')
              StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance
                        .collection('Barang')
                        .where('stok', isLessThanOrEqualTo: 10)
                        .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return CircularProgressIndicator();
                  if (snapshot.data!.docs.isEmpty) return SizedBox();
                  return Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Color.fromRGBO(255, 204, 0, 1),
                      border: Border.all(color: Color.fromRGBO(255, 204, 0, 1)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,

                      //textBaseline: TextBaseline.alphabetic,
                      children: [
                        ///Transform.translate(offset: Offset(0,6),),
                        Center(
                          child: Icon(
                            Icons.warning_rounded,
                            color: Colors.black,
                            size: 40,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  'Barang yang akan habis : ',
                                  style: TextStyle(
                                    fontFamily: 'Righteous',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              SizedBox(height: 2),
                              //const SizedBox(height: 8),
                              ...snapshot.data!.docs.map((e) {
                                final data = e.data() as Map<String, dynamic>;
                                return Text(
                                  // data['nama'],
                                  '• ${data['nama']} ( stok : ${data['stok']} )',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Righteous',
                                    fontSize: 14,
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                        // SizedBox(height: 8,),
                        // const SizedBox(height: 8,),
                        // ...snapshot.data!.docs.map((e) {
                        //   final data = e.data() as Map<String, dynamic>;
                        //   return Text(data['nama'], style: TextStyle(fontFamily: 'Righteous', fontSize: 14),);
                        // }).toList(),
                      ],
                    ),
                  );
                },
              ),
            SizedBox(height: 5),
            StreamBuilder(
              stream:
                  FirebaseFirestore.instance
                      .collection('Brand')
                      .orderBy('createdAt', descending: false)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return CircularProgressIndicator();
                final brands =
                    snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      DateTime createdAt;
                      if (data['createdAt'] is Timestamp) {
                        createdAt = (data['createdAt'] as Timestamp).toDate();
                      } else if (data['createdAt'] is String) {
                        createdAt =
                            DateTime.tryParse(data['createdAt']) ??
                            DateTime.now();
                      } else {
                        createdAt = DateTime.now();
                      }
                      return Brand(
                        id: doc.id,
                        nama: data['nama'],
                        gambarUrl: data['gambarUrl'],
                        createdAt: createdAt,
                      );
                    }).toList();
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        bool isSmall = constraints.maxWidth < 360;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: brands.length,
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent( 
                    //maxCrossAxisExtent: 198,      
                    maxCrossAxisExtent: isSmall ? 160 : 200,
                    //crossAxisCount: 2,
                     //mainAxisExtent: 12,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                    //childAspectRatio:  MediaQuery.of(context).size.width/ (MediaQuery.of(context).size.height /2),
                    childAspectRatio: isSmall ? 0.7 : 0.85,
                    //childAspectRatio: 0.75,
                  ),
                  itemBuilder: (context, index) {
                    final brand = brands[index];
                    String heroTag = 'brand-image-${brand.id}';
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => DetailBrandScreen(
                                  brand: brand,
                                  role: widget.role,
                                ),
                          ),
                        );
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        color: Colors.white,
                        elevation: 2,
                        child: Column(
                         // mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(10),
                              ),
                              child: Hero(
                                tag: heroTag,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(12),
                                    ),
                                  child:
                                      brand.gambarUrl.isNotEmpty
                                          ? AspectRatio(
                                            aspectRatio: 3/2,
                                            child: Image.memory(
                                              base64Decode(brand.gambarUrl),
                                              //width: double.infinity,
                                              //width: 154,
                                              //height: 110,
                                               fit: BoxFit.fitWidth,
                                              //fit: BoxFit.cover,
                                              //fit: BoxFit.contain,
                                            ),
                                          ) //Gambar tersimpan di firestore
                                          : Image.asset(
                                            'assets/logo CV AJS.jpg',
                                            //width: 154,
                                            //height: 110,
                                            fit: BoxFit.fitWidth,
                                          ),
                                ),
                              ),
                            ),
                            Padding(
                              // padding: const EdgeInsets.only(
                              //   left: 16,
                              //   top: 10,
                              //   bottom: 10,
                              // ),
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Text(
                                      brand.nama,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Righteous',
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                      
                );
                });

              },
            ),
          ],
        ),
      ),
    );
  }
}
