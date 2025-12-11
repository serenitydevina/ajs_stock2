import 'package:ajs_stock2/model/barang.dart';
import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Barang> _allResult = [];
  List<Barang> _resultList = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState(){
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }
  _onSearchChanged(){
    searchResultList();
  }
  searchResultList(){
    List<Barang> showResults = [];
    if(_searchController.text.isNotEmpty){
      for(var barang in _allResult){
        var name = barang.nama.toString().toLowerCase();
        if(name.contains(_searchController.text.toLowerCase())){
          showResults.add(barang);
        }
      }
    }else{
      showResults = List.from(_allResult);
    }
    setState((){
      _resultList = showResults;
    });
  }

  @override
  void dispose(){
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 60),
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Color.fromRGBO(193, 18, 31, 1.0),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: TextField(

                  controller: _searchController,
                  autofocus: false,
                  decoration: InputDecoration(

                    prefixIcon: Icon(Icons.search, color: Colors.white,),
                    hintText: 'Cari Produk',
                    prefixIconColor: Colors.white,
                    hintStyle: TextStyle(color: Colors.white),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                  style: TextStyle(color: Colors.white),
                ),
              ),
              ),
              SizedBox(
                height: 16,
              ),
        ]
        ),
      ),

    );
  }
}