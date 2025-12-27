import 'dart:convert';
import 'package:http/http.dart' as http;

class NotifikasiService {
   static String _vercel = 'https://ajs-stock-cloud.vercel.app/send';

  static Future<void> sendNotifikasi({
    required String namaBarang, 
    required int stok,
    }) async {
    try{
    final response = await http.post(Uri.parse(_vercel), 
    headers: {
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'namaBarang': namaBarang,
      'stok': stok,
    })
    );
    //if(response.statusCode != 200) throw Exception(response.body);
    if(response.statusCode == 200) print('Notifikasi berhasil dikirim');
    }catch(e){
      print('Error notif: $e');
    }
  }
}
