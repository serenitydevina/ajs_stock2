import 'package:ajs_stock2/model/itemTransaksi.dart';
import 'package:ajs_stock2/model/transaksi.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DetailInfoTransaksiScreen extends StatefulWidget {
  final Transaksi transaksi;
  //final ItemTransaksi itemTransaksi;
  const DetailInfoTransaksiScreen({super.key, required this.transaksi});

  @override
  State<DetailInfoTransaksiScreen> createState() => _DetailInfoTransaksiScreenState();
}

class _DetailInfoTransaksiScreenState extends State<DetailInfoTransaksiScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Detail Info Transaksi'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
        onPressed: (){
          Navigator.pop(context);
          }, 
          icon: Icon(Icons.arrow_back, color: Colors.black,)
          ),
      ),
      // body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      //   stream: FirebaseFirestore.instance
      //   .collection('Transaksi')
      //   .doc(widget.transaksi.id)
      //   .snapshots(), 
      //   builder: (context,snapshot){
      //     if (!snapshot.hasData || snapshot.data == null) {
      //       return const Center(child: CircularProgressIndicator());
      //     }

      //     if (!snapshot.data!.exists) {
      //       Future.microtask((){
      //         if(Navigator.canPop(context)) Navigator.pop(context);
      //       });
      //       return SizedBox();
      //     }
      //     final data = snapshot.data!.data()!;
      //     final kode = data['kode'] ?? '-';
      //     final nama = data['nama'] ?? '-';
      //     final tanggal = data['tanggal'] ?? '-';
      //     final jenisTransaksi = data['jenisTransaksi'] ?? '-';
      //     final pembuat = data['userId'] ?? '-';
      //   }
      //   ),
    );
  }
}