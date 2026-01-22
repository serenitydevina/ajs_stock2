import 'package:ajs_stock2/model/supplier.dart';
import 'package:ajs_stock2/screen/detail_info_supplier_screen.dart';
import 'package:ajs_stock2/screen/tambahSupplier_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DetailSupplierScreen extends StatefulWidget {
  final String role;
  const DetailSupplierScreen({super.key, required this.role});

  @override
  State<DetailSupplierScreen> createState() => _DetailsupplierScreenState();
}

class _DetailsupplierScreenState extends State<DetailSupplierScreen> {
  List<Supplier> _allResult = [];
  List<Supplier> _resultList = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  _onSearchChanged() {
    searchResultList();
  }

  searchResultList() {
    List<Supplier> showResults = [];
    if (_searchController.text.isNotEmpty) {
      for (var supplier in _allResult) {
        var name = supplier.nama.toLowerCase();
        var search = _searchController.text.toLowerCase();
        var brand = supplier.brandNama.any(
          (x) => x.toLowerCase().contains(search),
        );
        if (name.contains(search) || brand) {
          showResults.add(supplier);
        }
      }
    } else {
      showResults = List.from(_resultList);
    }
    if (!mounted) return;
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
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text('Supplier', style: TextStyle(color: Colors.black)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Color.fromRGBO(193, 18, 31, 1.0),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: false,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: Colors.white),
                    hintText: 'Cari Supplier',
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
                      .collection('Supplier')
                      .orderBy('nama', descending: false)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return Center(child: CircularProgressIndicator());
                _allResult =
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
                      return Supplier(
                        id: doc.id,
                        nama: data['nama'],
                        brandId: List<String>.from(data['brandId'] ?? []),
                        brandNama: List<String>.from(data['brandNama'] ?? []),
                        alamat: data['alamat'],
                        telp: data['telp'],
                        createdAt: createdAt,
                      );
                    }).toList();

                if (_searchController.text.isEmpty) {
                  _resultList = List.from(_allResult);
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _resultList.length,
                  itemBuilder: (context, index) {
                    final supplier = _resultList[index];
                    return Container(
                      margin: const EdgeInsets.all(4),
                      padding: EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(
                          supplier.nama,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle:
                            supplier.brandId.isEmpty
                                ? const Text(
                                  "-",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white),
                                )
                                : StreamBuilder<QuerySnapshot>(
                                  stream:
                                      FirebaseFirestore.instance
                                          .collection('Brand')
                                          .where(
                                            FieldPath.documentId,
                                            whereIn: supplier.brandId,
                                          )
                                          .snapshots(),
                                  builder: (context, brandSnap) {
                                    if (!brandSnap.hasData)
                                      return Text(
                                        "-",
                                        style: TextStyle(color: Colors.white),
                                      );

                                    final brandNames =
                                        brandSnap.data!.docs.map((doc) {
                                          final b =
                                              doc.data()
                                                  as Map<String, dynamic>;
                                          return b['nama'] ?? "-";
                                        }).toList();

                                    return Text(
                                      brandNames.isEmpty
                                          ? "-"
                                          : brandNames.join(", "),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white),
                                    );
                                  },
                                ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => DetailInfoSupplierScreen(
                                    supplier: supplier,
                                    role: widget.role,
                                  ),
                            ),
                          );
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: Color.fromRGBO(193, 18, 31, 1.0),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton:
          widget.role == "pimpinan" || widget.role == "admin"
              ? FloatingActionButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => TambahSupplierScreen(),
                    ),
                  );
                },
                child: Icon(Icons.add),
                foregroundColor: Colors.white,
                backgroundColor: Color.fromRGBO(120, 0, 0, 1.0),
                shape: CircleBorder(),
              )
              : null,
    );
  }
}
