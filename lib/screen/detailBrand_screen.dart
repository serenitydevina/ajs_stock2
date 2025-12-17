import 'package:ajs_stock2/model/brand.dart';
import 'package:ajs_stock2/screen/editBrand_screen.dart';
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
      ),
      body: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
        .collection('Barang')
        .where('brandId', isEqualTo: widget.brand.id)
        .snapshots(),
      builder: (context, snapshot){
        if(!snapshot.hasData){
          return Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data!.docs;
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index){
            final barang = data[index].data() as Map<String, dynamic>;
            return ListTile(
              title: Text(barang['nama']),
              subtitle: Text(barang['harga']),
              trailing: IconButton(
                icon: Icon(Icons.edit),
                onPressed: () {}
              )
              );
          }
          );
      },
      ),
      );
    // floatingActionButton: widget.role == "pimpinan"?buildSpeedDial() :widget.role == "admin"
    // ? FloatingActionButton(
    //   onPressed:(){
    //     Navigator.of(context).push(MaterialPageRoute(builder: (context) => TambahBarangScreen()));
    // }, 
    // child: Icon(Icons.add),
    // foregroundColor: Colors.white,
    // backgroundColor: Color.fromRGBO(120, 0, 0, 1.0),
    // shape: CircleBorder(),
    //  ) : null,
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