import 'package:flutter/material.dart';

class TambahtransaksiScreen extends StatefulWidget {
  const TambahtransaksiScreen({super.key});

  @override
  State<TambahtransaksiScreen> createState() => _TambahtransaksiScreenState();
}

class _TambahtransaksiScreenState extends State<TambahtransaksiScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Tambah Transaksi', style: TextStyle(color: Colors.black),),
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
            },
          icon: Icon(Icons.arrow_back, color: Colors.black,),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(5.0),
              ),

          ],
        ),
      ),
    );
  }
}