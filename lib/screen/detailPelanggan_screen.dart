import 'package:ajs_stock2/model/pelanggan.dart';
import 'package:ajs_stock2/screen/detail_info_pelanggan_screen.dart';
import 'package:ajs_stock2/screen/tambahPelanggan_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DetailpelangganScreen extends StatefulWidget {
  final String role;
  const DetailpelangganScreen({super.key, required this.role});

  @override
  State<DetailpelangganScreen> createState() => _DetailpelangganScreenState();
}

class _DetailpelangganScreenState extends State<DetailpelangganScreen> {
  List<Pelanggan> _allResult = [];
  List<Pelanggan> _resultList = [];
  final TextEditingController _searchController = TextEditingController();

@override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }
  _onSearchChanged() {
    //print(_searchController.text);
    searchResultList();
  }

  searchResultList(){
    List<Pelanggan>showResults = [];
    if(_searchController.text.isNotEmpty){
      //showResults = _resultList.where((element) => element['nama'].toString().toLowerCase().contains(_searchController.text.toLowerCase())).toList();
      for(var pelanggan in _allResult){
        var name = pelanggan.nama.toString().toLowerCase();
        var kota = pelanggan.asal.toString().toLowerCase();
        if(name.contains(_searchController.text.toLowerCase()) || kota.contains(_searchController.text.toLowerCase())){
          showResults.add(pelanggan);
        }
      }
    }else{
      showResults = List.from(_resultList);
    }
    setState(() {
      _resultList = showResults;
    });
    //return showResults;
  }

  @override
  void dispose() {
    _searchController..removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);}, 
          icon: Icon(Icons.arrow_back, color: Colors.black,),
        ),
        title: Text('Pelanggan', style: TextStyle(color: Colors.black),
        ),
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
                  style: TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: "Cari Pelanggan",
                    hintStyle: TextStyle(color: Colors.white),
                    prefixIcon: Icon(Icons.search),
                    prefixIconColor: Colors.white,
                    border: InputBorder.none,
                    // focusedBorder: OutlineInputBorder(
                    //   borderSide: BorderSide(color: Colors.black),
                    // ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              ), 
              const SizedBox(
                height: 16,
                ),
                StreamBuilder<QuerySnapshot>(
                  stream: 
                  FirebaseFirestore.instance.collection('Pelanggan').orderBy('nama', descending: false).snapshots(),
                   builder: (context, snapshot) {
                     if(!snapshot.hasData) return Center(child: CircularProgressIndicator(),);
                    // final pelanggan = snapshot.data!.docs.map((doc){
                    //   final data = doc.data() as Map<String, dynamic>;
                    //     DateTime createdAt;
                    //     if (data['createdAt'] is Timestamp) {
                    //       createdAt = (data['createdAt'] as Timestamp).toDate();
                    //     } else if (data['createdAt'] is String) {
                    //       createdAt =
                    //           DateTime.tryParse(data['createdAt']) ??
                    //           DateTime.now();
                    //     } else {
                    //       createdAt = DateTime.now();
                    //     }
                    _allResult = snapshot.data!.docs.map((doc) {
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
                        return Pelanggan(
                          id: doc.id,
                          nama: data['nama'],
                          asal: data['asal'],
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
                    final pelanggan = _resultList[index];
                    return Container(
                      margin: const EdgeInsets.all(4),
                      padding: EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(
                          pelanggan.nama,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          pelanggan.asal,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => DetailInfoPelangganScreen(pelanggan: pelanggan, role: widget.role,),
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
            widget.role == "pimpinan" || widget.role == "admin" ?
              FloatingActionButton(
                onPressed: (){
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => TambahpelangganScreen()));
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