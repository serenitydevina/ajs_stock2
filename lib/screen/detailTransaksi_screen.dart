import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/model/transaksi.dart';
import 'package:ajs_stock2/screen/detail_info_transaksi_screen.dart';
import 'package:ajs_stock2/screen/tambahTransaksiKeluar_screen.dart';
import 'package:ajs_stock2/screen/tambahTransaksiMasuk_screen.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class DetailTransaksiScreen extends StatefulWidget {
  final String role;

  const DetailTransaksiScreen({super.key, required this.role});

  @override
  State<DetailTransaksiScreen> createState() => _DetailtransaksiScreenState();
}

class _DetailtransaksiScreenState extends State<DetailTransaksiScreen> {
  JenisTransaksi? selectedJenis;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Transaksi', style: TextStyle(color: Colors.black),),
        leading: IconButton(
        onPressed: (){
          Navigator.pop(context);
          },
        icon: Icon(Icons.arrow_back, color: Colors.black,),
      ),
      ),
      body: SingleChildScrollView(
        padding : EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField2<JenisTransaksi?>(
              value: selectedJenis,
              isExpanded: true,
              isDense: false,
              decoration: InputDecoration(
                //labelText: 'Jenis Transaksi',
                //labelStyle: TextStyle(color: Colors.black),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black)
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black)
                ),
              ),
              items: [
                DropdownMenuItem<JenisTransaksi?>(
                  value: null,
                  child: Text('Semua', style: TextStyle(color: Colors.black),),
                ),
                ...JenisTransaksi.values.map((e) =>
                 DropdownMenuItem<JenisTransaksi?>(
                  value : e,
                  child: Text(e.label, style: TextStyle(color: Colors.black),
                  ),
                ),
                ).toList(),
              ], 
              onChanged: (value){
                setState(() {
                  selectedJenis = value;
                });
              },
            ),
            StreamBuilder<QuerySnapshot>(
  stream: buildQuery().snapshots(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return const CircularProgressIndicator();
    }

    final docs = snapshot.data!.docs;

    if (docs.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(child: Text('Tidak ada transaksi',textAlign: TextAlign.center,)),
        ],
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final data = docs[index].data() as Map<String, dynamic>;
        //final transaksi = Transaksi.fromDocument(docs[index]);
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: ListTile(
            //contentPadding: EdgeInsets.all(8),
            title: Text(data['nama'] ?? ''),
            subtitle: Text(
              data['jenisTransaksi'] == 'masuk'
                  ? 'Barang Masuk'
                  : 'Barang Keluar',
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            tileColor: data['jenisTransaksi'] == 'masuk'? Color.fromRGBO(102, 155, 188, 1.0) : Color.fromRGBO(193, 18, 31, 1.0),
             titleTextStyle: TextStyle(color: Colors.white),
             subtitleTextStyle: TextStyle(color: Colors.white),
             onTap: () {
               
               Navigator.of(context).push(MaterialPageRoute(builder: (context) => DetailInfoTransaksiScreen(transaksi: Transaksi.fromDocument(docs[index])))); 
             },
          ),
        );
      },
    );
  },
),
          ],
      ),
      ),
      //  floatingActionButton:
      //       widget.role == "pimpinan" || widget.role == "admin" ?
      //         FloatingActionButton(
      //           onPressed: (){
      //             Navigator.of(context).push(MaterialPageRoute(builder: (context) => TambahtransaksiScreen()));
      //         }, 
      //        child: Icon(Icons.add),
      //        foregroundColor: Colors.white, 
      //        backgroundColor: Color.fromRGBO(120, 0, 0, 1.0),
      //        shape: CircleBorder(),
      //         )
      //         : null,

      floatingActionButton: widget.role == "pimpinan"?buildSpeedDial() 
      : null
    );
    
    
    
    
  }
  
  Query buildQuery() {
  Query query = FirebaseFirestore.instance
      .collection('Transaksi')
      .orderBy('createdAt', descending: true);

  if (selectedJenis != null) {
    query = query.where(
      'jenisTransaksi',
      isEqualTo: selectedJenis!.name,
    );
  }
  return query;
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
          label: 'Barang Masuk',
          labelStyle: TextStyle(fontSize: 18.0,color: Colors.white),
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => TambahTransaksiMasukScreen()));
          },
        ),
        SpeedDialChild(
          child: Icon(Icons.outbox, color: Colors.white,),
          backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
          labelBackgroundColor:  Color.fromRGBO(193, 18, 31, 1.0),
          label: 'Barang Keluar',
          labelStyle: TextStyle(fontSize: 18.0, color: Colors.white),
          onTap: (){
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => TambahtransaksikeluarScreen()));
          },
        )
      ]
    );
  }
}

