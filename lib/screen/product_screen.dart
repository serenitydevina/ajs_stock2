import 'dart:convert';

import 'package:ajs_stock2/model/barang.dart';
import 'package:ajs_stock2/screen/detailBarang_screen.dart';
import 'package:ajs_stock2/screen/full_image_screen.dart';
import 'package:ajs_stock2/screen/tambahBarang_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProdukScreen extends StatefulWidget {
  final String role;
  const ProdukScreen({super.key, required this.role});

  @override
  State<ProdukScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<ProdukScreen> {
  List<Barang> _allResult = [];
  List<Barang> _resultList = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  _onSearchChanged() {
    searchResultList();
  }

  String normalize(String text) {
    return text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  searchResultList() {
    final query = normalize(_searchController.text);
    List<Barang> showResults = [];
    if (query.isNotEmpty) {
      for (var barang in _allResult) {
        final nama = normalize(barang.nama);
        final kategori = normalize(barang.kategori);
        final brand = normalize(barang.brandNama);

        if (nama.contains(query) ||
            kategori.contains(query) ||
            brand.contains(query)) {
          showResults.add(barang);
        }
      }
    } else {
      showResults = List.from(_allResult);
    }

    setState(() {
      _resultList = showResults;
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 60),
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Color.fromRGBO(193, 18, 31, 1.0),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: false,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: Colors.white),
                    hintText: 'Cari Produk',
                    prefixIconColor: Colors.white,
                    hintStyle: TextStyle(color: Colors.white),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 16),
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('Barang')
                      .orderBy('nama', descending: false)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }
                _allResult =
                    snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      DateTime createdAt;
                      if (data['createdAt'] is Timestamp) {
                        createdAt = (data['createdAt'] as Timestamp).toDate();
                      } else {
                        createdAt = data['createdAt'];
                      }
                      return Barang(
                        id: doc.id,
                        nama: data['nama'],
                        kategori: data['kategori'],
                        harga: data['harga'],
                        //stok: int.parse(data['stok']),
                        stok: data['stok'] as int,
                        createdAt: createdAt,
                        brandId: data['brandId'],
                        brandNama: data['brandNama'],
                        gambarUrl: data['gambarUrl'] ?? '',
                        lokasi: data['lokasi'],
                        deskripsi: data['deskripsi'],
                      );
                    }).toList();
                if (_searchController.text.isEmpty) {
                  _resultList = List.from(_allResult);
                }
                return ListView.builder(
                  padding: EdgeInsets.all(8),
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _resultList.length,
                  itemBuilder: (context, index) {
                    final barang = _resultList[index];
                    return Card(
                      clipBehavior: Clip.antiAlias,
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
                                  (context) => DetailBarangScreen(
                                    barang: barang,
                                    role: widget.role,
                                  ),
                            ),
                          );
                        },
                        child: SizedBox(
                          child: Row(
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: 80,
                                  maxWidth: 110,
                                  minHeight: 90,
                                  // maxHeight: 80,
                                ),
                                child: AspectRatio(
                                  aspectRatio: 1 / 1,
                                  child: GestureDetector(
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
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) {
                                            return FullImageScreen(
                                              imageBase64: barang.gambarUrl,
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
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
                                      // Text(
                                      //   "${barang.brandNama} / ${barang.kategori}",
                                      //   style: TextStyle(
                                      //     color: Colors.white,
                                      //   ),
                                      //   maxLines: 1,
                                      //   overflow: TextOverflow.ellipsis,
                                      // ),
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
                                    Text(
                                      "Stok",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                      ),
                                    ),
                                    Text(
                                      barang.stok.toString(),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
      // floatingActionButton:
      //    FloatingActionButton(
      //           onPressed: () {
      //             Navigator.of(context).push(
      //               MaterialPageRoute(
      //                 builder: (context) => TambahBarangScreen(),
      //               ),
      //             );
      //           },
      //           child: Icon(Icons.add),
      //           foregroundColor: Colors.white,
      //           backgroundColor: Color.fromRGBO(120, 0, 0, 1.0),
      //           shape: CircleBorder(),
      //         )
      //: null,
    );
  }
}
