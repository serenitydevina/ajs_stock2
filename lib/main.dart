import 'package:ajs_stock2/firebase_options.dart';
import 'package:ajs_stock2/screen/home_screen.dart';
import 'package:ajs_stock2/screen/login_screen.dart';
import 'package:ajs_stock2/screen/profile_screen.dart';
import 'package:ajs_stock2/screen/register_screen.dart';
import 'package:ajs_stock2/screen/product_screen.dart';
import 'package:ajs_stock2/screen/tambahBarang_screen.dart';
import 'package:ajs_stock2/screen/tambahBrand_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:ajs_stock2/screen/splash_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> requestNotificationPermission() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //   //print('Got a message : ${message.notification?.title}');
  //   flutterLocalNotificationsPlugin.show(
  //     0,
  //     message.notification?.title,
  //     message.notification?.body,
  //     NotificationDetails(
  //       android: AndroidNotificationDetails(
  //         'stok_channel',
  //         'peringatan stok menipis',
  //         importance: Importance.max,
  //         priority: Priority.high,
  //       ),
  //     ),
  //   );
  // });

  // FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //   print('A new onMessageOpenedApp event was published!');
  // });

    if(settings.authorizationStatus == AuthorizationStatus.authorized){
      print('Izin Notifikasi diberikan');
    }else if (settings.authorizationStatus == AuthorizationStatus.provisional){
      print('Izin Notifikasi sementara diberikan');
    }else{
      print('Izin Notifikasi tidak diberikan');
    }
}

void setupFCMListeners() {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    // if (message.data.isNotEmpty) {
    //   await showNotificationFromData(message.data);
    // } 
    // else if (message.notification != null) {
    //   await showBasicNotification(
    //     message.notification!.title,
    //     message.notification!.body,
    //   );
    // }
    print('=== FCM MESSAGE MASUK ===');
    print('Notification: ${message.notification}');
    print('Data: ${message.data}');
    print('========================');

    if (message.notification != null) {
      await showBasicNotification(
        message.notification!.title,
        message.notification!.body,
      );
    }
  });
}

Future<void> showBasicNotification(String? title, String? body) async {
  final android = AndroidNotificationDetails(
    'stok_channel',
    'Peringatan Stok Menipis',
    importance: Importance.max,
    priority: Priority.high,
  );
  final platform = NotificationDetails(android: android);
  await flutterLocalNotificationsPlugin.show(
    0,
    title,
    body,
    platform,
  );
}
Future<void> showNotificationFromData(Map<String, dynamic> data) async {
  final title = data['title'] ?? 'Pesan Baru';
  final body = data['body'] ?? '';
  // final sender = data['senderName'] ?? 'Pengirim tidak diketahui';
  // final time = data['sentAt'] ?? '';
  // final photoUrl = data['senderPhotoUrl'] ?? '';

  // ByteArrayAndroidBitmap? largeIconBitmap;
  // if (photoUrl.isNotEmpty) {
  //   final base64 = await _networkImageToBase64(photoUrl);
  //   if (base64 != null) {
  //     largeIconBitmap = ByteArrayAndroidBitmap.fromBase64String(base64);
  //   }
  // }

  // final styleInfo =
  //     largeIconBitmap != null
  //         ? BigPictureStyleInformation(
  //           largeIconBitmap,
  //           contentTitle: title,
  //           summaryText: '$body\n\nDari: $sender - $time',
  //           largeIcon: largeIconBitmap,
  //           hideExpandedLargeIcon: true,
  //         )
  //         : BigTextStyleInformation(
  //           '$body\n\nDari: $sender\nWaktu: $time',
  //           contentTitle: title,
  //         );

  // final simpleStyleInfo = BigTextStyleInformation(
  //   '$body\n\nDari: $sender\nWaktu: $time',
  //   contentTitle: title,
  // );

  final androidDetails = AndroidNotificationDetails(
    'stok_channel',
    'Peringatan Stok Menipis',
    channelDescription: 'Notifikasi dengan detail tambahan',
    //styleInformation: simpleStyleInfo,
    //largeIcon: largeIconBitmap,
    importance: Importance.max,
    priority: Priority.max,
  );

  final platform = NotificationDetails(android: androidDetails);
  await flutterLocalNotificationsPlugin.show(1, title, body, platform);
}

// Future<String?> _networkImageToBase64(String url) async {
//   try {
//     final response = await http.get(Uri.parse(url));
//     if (response.statusCode == 200) {
//       return base64Encode(response.bodyBytes);
//     }
//   } catch (_) {}
//   return null;
// }

Future<void> subscribeToTopic() async {
  await FirebaseMessaging.instance.subscribeToTopic('stok-alert');
}

Future<void> unsubscribeFromTopic() async {
  await FirebaseMessaging.instance.unsubscribeFromTopic('stok-alert');
}

Future<void> handleTopic(String role) async {
  if(role == 'pimpinan') {
    await subscribeToTopic();
  }else {
    await unsubscribeFromTopic();
  }
  //await subscribeToTopic(topic);
}

// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
// //  final notification = message.notification;
// //   if (notification != null) {
// //     flutterLocalNotificationsPlugin.show(
// //       notification.hashCode,
// //       notification.title,
// //       notification.body,
// //       NotificationDetails(
// //         android: AndroidNotificationDetails(
// //           'stok_channel',
// //           'Peringatan Stok Menipis',
// //           importance: Importance.max,
// //           priority: Priority.high,
// //         ),
// //       ),
// //     );
// //   }
// if (message.data.isNotEmpty) {
//     //await showNotificationFromData(message.data);
//     final title = message.data['title'] ?? 'Pesan Baru';
//     final body = message.data['body'] ?? '';
//     //await showBasicNotification(title, body);
//   //   const AndroidNotificationChannel channel = AndroidNotificationChannel(
//   //   'stok_channel',
//   //   'Peringatan Stok Menipis',
//   //   importance: Importance.max,
//   // );
//   const androidDetails = AndroidNotificationDetails(
//       'stok_channel',
//       'Peringatan Stok Menipis',
//       importance: Importance.max,
//       priority: Priority.high,
//     );
// const platformDetails = NotificationDetails(
//   android: androidDetails
  
// );
// await flutterLocalNotificationsPlugin.show(
//   message.hashCode, 
//   title, 
//   body, 
//   platformDetails);
//   } 
//   // else {
//   //   await showBasicNotification(
//   //     message.notification!.title,
//   //     message.notification!.body,
//   //   );
//   // }
// }

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final FlutterLocalNotificationsPlugin fln =
      FlutterLocalNotificationsPlugin();

  const AndroidInitializationSettings androidInit =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings =
      InitializationSettings(android: androidInit);

  await fln.initialize(initSettings);

  const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
    'stok_channel',
    'Peringatan Stok Menipis',
    importance: Importance.max,
    priority: Priority.high,
  );

  const NotificationDetails platformDetails =
      NotificationDetails(android: androidDetails);

  // final title = message.data['title'] ?? 'Notifikasi';
  // final body = message.data['body'] ?? '';
  final title = message.notification?.title ?? 'Notifikasi';
final body = message.notification?.body ?? '';


  await fln.show(
    message.hashCode,
    title,
    body,
    platformDetails,
  );
}


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print('MAIN() START');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
    print('FIREBASE INIT DONE');

  await FirebaseMessaging.instance.subscribeToTopic('stok-alert');
  print('SUBSCRIBE ke topic stok-alert');

FirebaseMessaging.onBackgroundMessage(
    _firebaseMessagingBackgroundHandler,
  );
  const AndroidInitializationSettings androidInit =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings settings = InitializationSettings(
    android: androidInit,
    iOS: DarwinInitializationSettings(),
  );

  await flutterLocalNotificationsPlugin.initialize(settings);

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'stok_channel',
  'Peringatan Stok Menipis',
  description: 'Notifikasi stok menipis',
  importance: Importance.max,
);
  

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  setupFCMListeners();

  await requestNotificationPermission();

  runApp(const MainApp());
}


Future<void> tokenFCM() async{
String? token = await FirebaseMessaging.instance.getToken();
print('FCM Token: $token');
}


@override

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AJS STOCK',
      theme: ThemeData(
        fontFamily: 'Righteous', 
        scaffoldBackgroundColor: Color.fromRGBO(253, 240, 213, 1.0),
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        //colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SplashScreen(),
      initialRoute: '/',
      routes: {
        '/splash': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/staffGudang': (context) => MainScreen(role: 'Staff Gudang',),
        '/admin': (context) => MainScreen(role: 'admin',),
        '/pimpinan': (context) => MainScreen(role: 'pimpinan',),
      }
    );
  }
}

class MainScreen extends StatefulWidget {
  final String role;
  const MainScreen({super.key, required this.role,});

 Future<bool> _onWillPop(BuildContext context) async {
    return (await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog( 
        backgroundColor:  Color.fromRGBO(102, 155, 188, 1.0),
        title: const Text('Anda yakin ingin keluar?', style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0),
        ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Tidak', style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0)),),
          ),
          TextButton(
            onPressed: () => SystemNavigator.pop(),
            child: const Text('Ya', style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0)),),
          ),
        ],
      ),
    )) ?? false;
  }

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".



  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late List<Widget> _screens;


   


  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(role: widget.role),
      ProdukScreen(role: widget.role,),
      ProfileScreen(role: widget.role,),
    ];
    tokenFCM();
    //handleTopic(widget.role);
  //    Future.delayed(const Duration(seconds: 2), () {
  //   showBasicNotification(
  //     'TEST NOTIF',
  //     'Kalau ini muncul, setup SUDAH BENAR',
  //   );
  // });
  
  }
  
  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return PopScope(
     canPop: false,
     onPopInvokedWithResult: (didPop, result) async {
       if(didPop) return;
       final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
              backgroundColor:  Color.fromRGBO(102, 155, 188, 1.0),
            title: const Text('Konfirmasi', style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0))),
            content: const Text('Ingin keluar dari aplikasi ini?', style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0))),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Tidak', style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0))),
              ),
              TextButton(
                onPressed: () => SystemNavigator.pop(),
                child: const Text('Ya', style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0))),
              ),
            ],
          ),
        ) ??
        false;

    if (shouldExit) {
      SystemNavigator.pop();
    }
  },
      child: Scaffold(
       body: _screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            _buildBottomNavigationBarItem(
              icon: Icons.home, 
              label: 'Home', 
              isSelected: _currentIndex == 0,
              context: context,
              ),
            _buildBottomNavigationBarItem(
              icon: Icons.warehouse, 
              label: 'Produk', 
              isSelected: _currentIndex == 1,
              context: context,
              ),
            _buildBottomNavigationBarItem(
              icon: Icons.person, 
              label: 'Profile', 
              isSelected: _currentIndex == 2,
              context: context,
              ),
          ],
          backgroundColor: Color.fromRGBO(193, 18, 31, 1.0) ,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white,
        ),
        floatingActionButton: 
        _buildFAB(context),
      ),
    );
    
  }
  BottomNavigationBarItem _buildBottomNavigationBarItem({
    required IconData icon,
    required String label,
    required bool isSelected ,
    required BuildContext context,
  }) {
    return BottomNavigationBarItem(
     icon: Stack(
      alignment: Alignment.center,
      children: [
        if(isSelected)
        Container(
          width: 64,
          height: 32,
          decoration: BoxDecoration(
            //shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(16),
            color: Color.fromRGBO(0, 48, 73, 1.0),
          ),
        ),
        Icon(icon),
      ]
     ),
     label: label,
    );
  }
  Widget? _buildFAB(BuildContext context) {
  // HOME → Tambah Brand
  if (_currentIndex == 0 &&
      (widget.role == 'pimpinan' || widget.role == 'admin')) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TambahbrandScreen(),
          ),
        );
      },
      backgroundColor: 
      // Color.fromRGBO(193, 18, 31, 1.0),
       Color.fromRGBO(120, 0, 0, 1.0),
      foregroundColor: Colors.white,
      child: Icon(Icons.add),
      shape: CircleBorder(),
    );
  }

  // PRODUK → Tambah Barang
  if (_currentIndex == 1 && widget.role == 'pimpinan' || widget.role == 'admin') {
    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TambahBarangScreen(),
          ),
        );
      },
      backgroundColor: Color.fromRGBO(120, 0, 0, 1.0),
      foregroundColor: Colors.white,
      child: Icon(Icons.add),
      shape: CircleBorder(),
    );
  }
  return null;
}

}