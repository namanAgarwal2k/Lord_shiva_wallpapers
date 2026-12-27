import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('meditation loops stay under -6 dBFS with quiet DC and continuous seams', () {
    const files = [
      'assets/audio/om_namah_shivaya.wav',
      'assets/audio/mahamrityunjaya.wav',
      'assets/audio/himalayan_tanpura.wav',
      'assets/audio/temple_bell.wav',
    ];
    for (final path in files) {
      final wav = _readWav(File(path));
      expect(wav.samples, isNotEmpty, reason: path);
      final peak = wav.samples.map((s) => s.abs()).reduce((a, b) => a > b ? a : b);
      final dc = wav.samples.reduce((a, b) => a + b) / wav.samples.length;
      expect(peak, lessThanOrEqualTo(0.502), reason: '$path peak $peak');
      expect(dc.abs(), lessThan(0.01), reason: '$path dc $dc');
      if (!path.endsWith('temple_bell.wav')) {
        final seam = (wav.samples.first - wav.samples.last).abs();
        final step = (wav.samples[1] - wav.samples.first).abs();
        expect(seam, lessThanOrEqualTo(step * 1.8 + 0.01), reason: '$path seam $seam');
      } else {
        expect(wav.samples.last.abs(), lessThan(0.02));
      }
    }
  });
}

class _Wav {
  _Wav(this.samples);
  final List<double> samples;
}

_Wav _readWav(File file) {
  final bytes = file.readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
  expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
  var offset = 12;
  var dataOffset = -1;
  var dataSize = 0;
  while (offset + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final size = data.getUint32(offset + 4, Endian.little);
    if (id == 'data') {
      dataOffset = offset + 8;
      dataSize = size;
      break;
    }
    offset += 8 + size;
  }
  expect(dataOffset, greaterThan(0));
  final samples = <double>[];
  for (var i = 0; i < dataSize; i += 2) {
    samples.add(data.getInt16(dataOffset + i, Endian.little) / 32767.0);
  }
  return _Wav(samples);
}
