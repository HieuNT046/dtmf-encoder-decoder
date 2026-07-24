import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../audio/audio_service.dart';
import '../dtmf/dtmf_core.dart';
import '../dtmf/wav.dart';

/// Man hinh Encode: nhap chuoi ky tu DTMF -> encode() -> phat qua loa / luu WAV.
class EncodeScreen extends StatefulWidget {
  const EncodeScreen({super.key, required this.audio});

  final AudioService audio;

  @override
  State<EncodeScreen> createState() => _EncodeScreenState();
}

class _EncodeScreenState extends State<EncodeScreen> {
  final TextEditingController _controller = TextEditingController(text: '1234A*#');
  String? _error;
  bool _busy = false;

  /// Cac ky tu hop le trong bang DTMF (de kiem tra input truoc khi encode).
  static final Set<String> _validChars = charToFreqs.keys.toSet();

  List<double>? _tryEncode() {
    final digits = _controller.text.trim().toUpperCase();
    if (digits.isEmpty) {
      setState(() => _error = 'Nhap it nhat 1 ky tu.');
      return null;
    }
    for (final ch in digits.split('')) {
      if (!_validChars.contains(ch)) {
        setState(() => _error = 'Ky tu khong hop le: "$ch" (chi 0-9, A-D, *, #).');
        return null;
      }
    }
    setState(() => _error = null);
    return encode(digits);
  }

  Future<void> _playPressed() async {
    final samples = _tryEncode();
    if (samples == null) return;
    setState(() => _busy = true);
    try {
      await widget.audio.playSamples(samples);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _savePressed() async {
    final samples = _tryEncode();
    if (samples == null) return;
    setState(() => _busy = true);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final digits = _controller.text.trim().toUpperCase();
      final path = '${dir.path}/dtmf_$digits.wav';
      await File(path).writeAsBytes(samplesToWav(samples));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Da luu WAV: $path')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Nhap chuoi ky tu DTMF (0-9, A-D, *, #):'),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: 'Vi du: 1234A*#',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : _playPressed,
            icon: const Icon(Icons.volume_up),
            label: const Text('Encode & Phat'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _savePressed,
            icon: const Icon(Icons.save),
            label: const Text('Luu ra file WAV'),
          ),
          if (_busy) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}
