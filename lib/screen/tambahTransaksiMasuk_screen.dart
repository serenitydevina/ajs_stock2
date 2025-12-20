import 'package:ajs_stock2/model/enums/jenis_transaksi.dart';
import 'package:ajs_stock2/model/itemTransaksi.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TambahTransaksiMasukScreen extends StatefulWidget {
  const TambahTransaksiMasukScreen({super.key});

  @override
  State<TambahTransaksiMasukScreen> createState() => __TambahTransaksiMasukScreenStateState();
}

class __TambahTransaksiMasukScreenStateState extends State<TambahTransaksiMasukScreen> {
  final TextEditingController _searchSupplierController = TextEditingController();
  final TextEditingController _searchBarangController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> supplierList = [];
  List<Map<String, dynamic>> barangList = [];
  List<ItemTransaksi> items = [];
  bool showSupplierList = false;
  bool showBarangList = false;
  String? selectedSupplier;
  String? selectedBarangId;
  String? selectedBarangNama;
  int jumlahBarang =0;
  String generateKode(){
    final now = DateTime.now();
    return "TR-${now.year}${now.month}${now.day}";
  }

 Future<void> _pilihTanggal() async {
    DateTime? _picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (_picked != null) {
      setState(() {
        _dateController.text = _picked.toString().split(" ")[0];
      });
    }
  }

  void tambahItem(){
    if(selectedBarangId == null  || jumlahBarang <=0) return;

    setState(() {
      items.add(ItemTransaksi(
        //id: '', 
        barangId: selectedBarangId!, 
        barangNama: selectedBarangNama!,
        jumlah: jumlahBarang, 
      ),
      );
      selectedBarangId = null;
      selectedBarangNama = null;
      _searchBarangController.clear();
      jumlahBarang = 0;
    });
  }

  Future<void> tambahTransaksiMasuk() async{
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User not found')),
      );
      return;
    }
    if(selectedSupplier == null|| items.isEmpty|| _dateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi')),
      );
      return;
      }
      final jumlah = int.tryParse(_jumlahController.text.trim());
    if (jumlah == null || jumlah <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jumlah harus angka positif')),
      );
      return;
    }

    FirebaseFirestore.instance.batch().set(FirebaseFirestore.instance.collection('Transaksi').doc(), {
      'kode': generateKode(),
      'nama': selectedSupplier,
      'jenisTransaksi' : JenisTransaksi.masuk,
      //'items': items.map((item) => item.toMap()).toList(),
      'jumlah': jumlah,
      'tanggal': _dateController.text,
      'userId': uid,
    });
    }
   
  








  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
    );
  }
}