import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shiv_wallpaper/services/japa_audio_service.dart';

void main() {
  test('japa audio tracks exist and are valid non-empty MP3/OGG short loops', () {
    expect(JapaAudioService.tracks.length, greaterThanOrEqualTo(7));
    for (final track in JapaAudioService.tracks) {
      final file = File('assets/${track.asset}');
      expect(file.existsSync(), isTrue, reason: '${track.asset} should exist');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(10 * 1024), reason: '${track.asset} too small');
      final hasId3 = bytes.length >= 3 &&
          bytes[0] == 0x49 &&
          bytes[1] == 0x44 &&
          bytes[2] == 0x33;
      final hasMp3Sync = bytes.length >= 2 && bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0;
      final hasOgg = bytes.length >= 4 &&
          bytes[0] == 0x4F &&
          bytes[1] == 0x67 &&
          bytes[2] == 0x67 &&
          bytes[3] == 0x53;
      expect(hasId3 || hasMp3Sync || hasOgg, isTrue, reason: '${track.asset} invalid audio header');
    }
  });
}
