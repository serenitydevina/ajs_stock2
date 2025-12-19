import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/screen/tambahTransaksi_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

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
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final data = docs[index].data() as Map<String, dynamic>;
        return ListTile(
          title: Text(data['namaBarang']),
          subtitle: Text(
            data['jenis'] == 'masuk'
                ? 'Barang Masuk'
                : 'Barang Keluar',
          ),
        );
      },
    );
  },
)
          ],
      ),
      ),
       floatingActionButton:
            widget.role == "pimpinan" || widget.role == "admin" ?
              FloatingActionButton(
                onPressed: (){
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => TambahtransaksiScreen()));
              }, 
             child: Icon(Icons.add),
             foregroundColor: Colors.white, 
             backgroundColor: Color.fromRGBO(120, 0, 0, 1.0),
             shape: CircleBorder(),
              )
              : null,
    );
    
    
  }
  
  Query buildQuery() {
  Query query = FirebaseFirestore.instance
      .collection('transaksi')
      .orderBy('createdAt', descending: true);

  if (selectedJenis != null) {
    query = query.where(
      'jenis',
      isEqualTo: selectedJenis!.name,
    );
  }
  return query;
}

}