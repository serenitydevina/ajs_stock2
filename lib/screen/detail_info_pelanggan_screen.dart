import 'package:ajs_stock2/model/pelanggan.dart';
import 'package:ajs_stock2/screen/editPelanggan_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DetailInfoPelangganScreen extends StatefulWidget {
  final Pelanggan pelanggan;
  final String role;
  const DetailInfoPelangganScreen({
    super.key,
    required this.pelanggan,
    required this.role,
  });

  @override
  State<DetailInfoPelangganScreen> createState() =>
      _DetailInfoPelangganScreenState();
}

class _DetailInfoPelangganScreenState extends State<DetailInfoPelangganScreen> {
  //final user =  FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
  }

  Future<bool> _deleteDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
            title: Text('Konfirmasi', style: TextStyle(color: Colors.white)),
            content: Text(
              'Apakah anda yakin ingin menghapus pelanggan ini?',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, true);
                  ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Pelanggan berhasil dihapus')),
                      );
                },
                child: Text('Hapus', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
    // if (confirm == true) {
    //   await FirebaseFirestore.instance
    //       .collection('Pelanggan')
    //       .doc(widget.pelanggan.id)
    //       .delete();
    //   Navigator.pop(context);
    // }
    return confirm ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: StreamBuilder<DocumentSnapshot>(
          stream:
              FirebaseFirestore.instance
                  .collection('Pelanggan')
                  .doc(widget.pelanggan.id)
                  .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData ||
                snapshot.data == null ||
                !snapshot.data!.exists) {
              return Text("Loading...");
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;
            return Text(data['nama'] ?? '');
          },
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: Colors.black),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance
                .collection('Pelanggan')
                .doc(widget.pelanggan.id)
                .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data == null) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.data!.exists) {
            // Jika data sudah dihapus → langsung tutup halaman
            Future.microtask(() {
              if (Navigator.canPop(context)) Navigator.pop(context);
            });
            return SizedBox();
          }

          final data = snapshot.data!.data()!;
          final nama = data['nama'] ?? '-';
          final asal = data['asal'] ?? '-';
          final alamat = data['alamat'] ?? '-';
          final telp = data['telp'] ?? '-';
          final pembuat = data['uid'] ?? '-';

          return SingleChildScrollView(
            child: Column(
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Icon(
                      Icons.account_circle,
                      size: 200,
                      color: Colors.black,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Text(
                    nama, textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 36),
                  ),
                ),
                Text(asal, textAlign: TextAlign.center, style: TextStyle(color: Colors.black, fontSize: 32)),
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    'Alamat : ', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 32),
                  ),
                ),
                Text(
                  alamat, 
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, fontSize: 30),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    'No Telepon : ', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 32),
                  ),
                ),
                Text(
                  telp,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, fontSize: 30),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 2, left: 8),
                  child: StreamBuilder<DocumentSnapshot>(
                    stream:
                        pembuat == '-' || pembuat.isEmpty
                            ? null
                            : FirebaseFirestore.instance
                                .collection("Users")
                                .doc(pembuat)
                                .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData || snapshot.data == null|| !snapshot.data!.exists) {
                        return 
                        // const Center(
                        //   child: CircularProgressIndicator(),
                        // );
                        Text(
                          "Pembuat : -",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        );
                      }
                      // final data =
                      //     snapshot.data!.data() as Map<String, dynamic>;
                      final data =
                          snapshot.data!.data() as Map<String, dynamic>;
                      final namaUser = data['userName']??'-';
                      return Text(
                        "Pembuat : ${namaUser}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: 8),
                Visibility(
                  visible: widget.role == "pimpinan" || widget.role == "admin",
                  child: ElevatedButton(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => EditPelangganScreen(
                                pelanggan: widget.pelanggan,
                              ),
                        ),
                      );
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Visibility(
                  visible: widget.role == "pimpinan" || widget.role == "admin",
                  child: ElevatedButton(
                    onPressed: () async {
                      //await FirebaseFirestore.instance.collection('Pelanggan').doc(widget.pelanggan.id).delete();
                      final confirm = await _deleteDialog();
                      if (confirm == true) {
                        await FirebaseFirestore.instance
                            .collection('Pelanggan')
                            .doc(widget.pelanggan.id)
                            .delete();
                        //Navigator.pop(context);
                      }
                      if(!mounted) return;

                      //Navigator.pop(context);

                      // ScaffoldMessenger.of(context).showSnackBar(
                      //   SnackBar(content: Text('Pelanggan berhasil dihapus')),
                      // );
                    },
                    child: Text(
                      'Hapus Pelanggan',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
