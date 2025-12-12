import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:image_picker/image_picker.dart'; // <-- Impor paket image_picker


// Handler untuk pesan background
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Pesan diterima di background: ${message.notification?.title}");
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  // --- Blok Inisialisasi Firebase ---
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  NotificationSettings settings =
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  print("Izin notifikasi: ${settings.authorizationStatus}");
  String? token = await FirebaseMessaging.instance.getToken();
  print("FCM Token: $token");
  // --- Akhir Blok Inisialisasi Firebase ---


  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo Firebase & Image Picker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // Atur halaman utama ke ImagePickerPage
      home: const ImagePickerPage(),
    );
  }
}


// --- WIDGET BARU UNTUK MENGAMBIL GAMBAR ---
class ImagePickerPage extends StatefulWidget {
  const ImagePickerPage({super.key});


  @override
  State<ImagePickerPage> createState() => _ImagePickerPageState();
}


class _ImagePickerPageState extends State<ImagePickerPage> {
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();


  // Fungsi untuk mengambil gambar dari galeri atau kamera
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
        });
      }
    } catch (e) {
      // Menangani error jika ada, misalnya pengguna menolak izin
      print('Gagal memilih gambar: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitur Multimedia'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Pilih Gambar',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),


            // Widget untuk menampilkan gambar yang dipilih
            _imageFile == null
                ? Container(
              width: 200,
              height: 200,
              color: Colors.grey[300],
              child: Icon(
                Icons.image,
                size: 100,
                color: Colors.grey[600],
              ),
            )
                : Image.file(
              File(_imageFile!.path),
              height: 200,
              width: 200,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 30),


            // Tombol untuk mengambil dari galeri
            ElevatedButton.icon(
              icon: const Icon(Icons.photo_library),
              label: const Text('Pilih dari Galeri'),
              onPressed: () => _pickImage(ImageSource.gallery),
            ),
            const SizedBox(height: 10),


            // Tombol untuk mengambil dari kamera
            ElevatedButton.icon(
              icon: const Icon(Icons.camera_alt),
              label: const Text('Ambil dari Kamera'),
              onPressed: () => _pickImage(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }
}
