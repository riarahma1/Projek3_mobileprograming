import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const NativeCallDemo(),
    );
  }
}

class NativeCallDemo extends StatefulWidget {
  const NativeCallDemo({super.key});

  @override
  State<NativeCallDemo> createState() => _NativeCallDemoState();
}

class _NativeCallDemoState extends State<NativeCallDemo> {
  // 1. Definisikan Channel dengan nama unik (HARUS sama di native)
  static const platform = MethodChannel('com.yourapp/device_info');
  String _osVersion = 'Unknown OS Version';

  // 2. Panggil method 'getOsVersion' secara asinkron
  Future<void> _getOsVersion() async {
    String osVersion;
    try {
      // Method Channel dipanggil di native
      final String result = await platform.invokeMethod('getOsVersion');
      osVersion = result;
    } on PlatformException catch (e) {
      osVersion = "Gagal mendapatkan versi OS: '${e.message}'.";
    }

    setState(() {
      _osVersion = osVersion;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ... UI elements
    return ElevatedButton(
      onPressed: _getOsVersion,
      child: Text('Get OS Version: $_osVersion'),
    );
  }
}
