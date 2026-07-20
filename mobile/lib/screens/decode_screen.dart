import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../audio/audio_service.dart';
import '../dtmf/dtmf_core.dart';
import '../dtmf/wav.dart';

/// Man hinh Decode: ghi am tu micro hoac chon file WAV -> decode() -> hien ket qua.
/// Co cong tac "Loc nhieu" (bandpass) de demo A/B chua-loc vs da-loc.
class DecodeScreen extends StatefulWidget {
  const DecodeScreen({super.key, required this.audio});

  final AudioService audio;

  @override
  State<DecodeScreen> createState() => _DecodeScreenState();
}

class _DecodeScreenState extends State<DecodeScreen> {
  bool _recording = false;
  bool _filter = false;
  bool _busy = false;
  String? _result;
  String? _info;

  Future<void> _toggleRecording() async {
    if (_recording) {
      setState(() => _busy = true);
      try {
        final samples = await widget.audio.stopRecordingToSamples();
        _decodeSamples(samples, source: 'micro (${samples.length} mau)');
      } finally {
        if (mounted) {
          setState(() {
            _recording = false;
            _busy = false;
          });
        }
      }
    } else {
      try {
        await widget.audio.startRecording();
        setState(() {
          _recording = true;
          _result = null;
          _info = 'Dang ghi am... bam lai de dung va giai ma.';
        });
      } on StateError catch (e) {
        setState(() => _info = e.message);
      }
    }
  }

  Future<void> _pickWavFile() async {
    final res = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['wav'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;
    setState(() => _busy = true);
    try {
      final file = res.files.first;
      final bytes = file.bytes ?? await File(file.path!).readAsBytes();
      final samples = wavToSamples(bytes);
      _decodeSamples(samples, source: 'file ${file.name}');
    } on FormatException catch (e) {
      setState(() => _info = 'Loi doc WAV: ${e.message}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _decodeSamples(List<double> samples, {required String source}) {
    if (samples.isEmpty) {
      setState(() {
        _result = null;
        _info = 'Khong co du lieu am thanh.';
      });
      return;
    }
    final decoded = decode(samples, filter: _filter);
    setState(() {
      _result = decoded;
      _info = 'Nguon: $source · Loc nhieu: ${_filter ? "BAT" : "TAT"}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            title: const Text('Loc nhieu (bandpass 650-1700 Hz)'),
            subtitle: const Text('Bat de loc truoc khi giai ma'),
            value: _filter,
            onChanged: _busy || _recording
                ? null
                : (v) => setState(() => _filter = v),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _busy ? null : _toggleRecording,
            icon: Icon(_recording ? Icons.stop : Icons.mic),
            label: Text(_recording ? 'Dung & Giai ma' : 'Ghi am tu micro'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy || _recording ? null : _pickWavFile,
            icon: const Icon(Icons.folder_open),
            label: const Text('Chon file WAV'),
          ),
          const SizedBox(height: 24),
          if (_busy) const Center(child: CircularProgressIndicator()),
          if (_result != null) ...[
            const Text('Ket qua giai ma:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _result!.isEmpty ? '(khong nhan dien duoc ky tu)' : _result!,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
          if (_info != null) ...[
            const SizedBox(height: 12),
            Text(_info!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
