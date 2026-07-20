import 'package:flutter/material.dart';

import 'audio/audio_service.dart';
import 'screens/decode_screen.dart';
import 'screens/encode_screen.dart';

void main() {
  runApp(const DtmfApp());
}

class DtmfApp extends StatelessWidget {
  const DtmfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DTMF Encoder/Decoder',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AudioService _audio = AudioService();
  int _index = 0;

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      EncodeScreen(audio: _audio),
      DecodeScreen(audio: _audio),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'DTMF · Encode' : 'DTMF · Decode'),
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dialpad), label: 'Encode'),
          NavigationDestination(icon: Icon(Icons.hearing), label: 'Decode'),
        ],
      ),
    );
  }
}
