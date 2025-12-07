import 'package:ajs_stock2/model/pelanggan.dart';
import 'package:ajs_stock2/screen/editPelanggan_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DetailInfoPelangganScreen extends StatefulWidget {
  final Pelanggan pelanggan;
  final String role;
  const DetailInfoPelangganScreen({super.key, required this.pelanggan,required this.role });

  @override
  State<DetailInfoPelangganScreen> createState() => _DetailInfoPelangganScreenState();
}

class _DetailInfoPelangganScreenState extends State<DetailInfoPelangganScreen> {
  final user =  FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
        .collection('Pelanggan')
        .doc(widget.pelanggan.id)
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
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
        .collection('Pelanggan')
        .doc(widget.pelanggan.id)
        .snapshots(),
        builder: (context, snapshot) {
          if(!snapshot.hasData){
            return CircularProgressIndicator();
            }
            //  if (!snapshot.hasData || snapshot.data == null || !snapshot.data!.exists) {
            // return Center(child: Text('Data pelanggan tidak ditemukan'));
            // }
            
            final data = snapshot.data!.data()!;
            final nama = (data['nama'] ?? '-') as String;
            final asal = (data['asal'] ?? '-') as String;
            final alamat = (data['alamat'] ?? '-') as String;
            final telp = (data['telp'] ?? '-') as String;
          return SingleChildScrollView(
            child: Column(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Icon(Icons.account_circle, size: 200, color: Colors.black,),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Text(nama, style: TextStyle(color: Colors.black, fontSize: 40),),
              ),
              Text(asal, style: TextStyle(color: Colors.black, fontSize: 32),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text('Alamat : ', style: TextStyle(color: Colors.black, fontSize: 32),),
                ),
              ),
              Text(alamat, style: TextStyle(color: Colors.black, fontSize: 32),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text('No Telepon : ', style: TextStyle(color: Colors.black, fontSize: 32),),
                ),
              ),
              Text(telp, style: TextStyle(color: Colors.black, fontSize: 32),),
          
              SizedBox(height: 8), 
              Visibility(
            visible: widget.role == "pimpinan",
            child: ElevatedButton(
              onPressed: () async{
          await Navigator.of(context).push(MaterialPageRoute(builder: (context) => EditPelangganScreen(pelanggan: widget.pelanggan)));
          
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
            visible: widget.role == "pimpinan",
            child: ElevatedButton(
              onPressed: () async{
          await FirebaseFirestore.instance.collection('Pelanggan').doc(widget.pelanggan.id).delete();
          
          Navigator.pop(context);
          
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Pelanggan berhasil dihapus')));
              },
              child: Text(
          'Hapus Pelanggan',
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
        }
      ),
    );
  }
}