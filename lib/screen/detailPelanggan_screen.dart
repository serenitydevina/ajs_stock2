import 'package:flutter/material.dart';

class DetailpelangganScreen extends StatefulWidget {
  final String role;
  const DetailpelangganScreen({super.key, required this.role});

  @override
  State<DetailpelangganScreen> createState() => _DetailpelangganScreenState();
}

class _DetailpelangganScreenState extends State<DetailpelangganScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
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
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const TextField(

                  autofocus: false,
                  decoration: InputDecoration(
                    hintText: "Cari Pelanggan",
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
             
              ),
              //floatingActionButton:
              //widget.role == "pimpinan" ?
              //FloatingActionButton(
                //onPressed: (){

              //}, 
             // child: Icon(Icons.add), backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),),
          ],
          
        ),
      ),
    );
  }
}