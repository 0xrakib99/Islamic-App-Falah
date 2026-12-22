import 'dart:async';
import 'dart:io';

import 'package:falah/data/surah_meta.dart';
import 'package:falah/services/quran_audio.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeBackend implements QuranAudioBackend {
  final eventsC = StreamController<QuranAudioEvent>.broadcast();
  final loaded = <String>[];
  bool playing = false;
  double? speed;
  bool failLoad = false;
  @override
  Stream<QuranAudioEvent> get events => eventsC.stream;
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Stream<Duration?> get duration => const Stream.empty();
  @override
  Stream<bool> get buffering => const Stream.empty();
  @override
  Future<void> load(String url) async {
    if (failLoad) throw Exception('no internet');
    loaded.add(url);
  }

  @override
  Future<void> play() async => playing = true;
  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> stop() async => playing = false;
  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> setSpeed(double s) async => speed = s;
  @override
  Future<void> dispose() async => eventsC.close();
}

void main() {
  final counts = surahMetas.map((m) => m.ayahCount).toList();

  test('global ayah mapping and CDN urls', () {
    expect(counts.length, 114);
    expect(counts.fold<int>(0, (a, b) => a + b), 6236);
    expect(globalAyahNumber(1, 1, counts), 1);
    expect(globalAyahNumber(1, 7, counts), 7);
    expect(globalAyahNumber(2, 1, counts), 8);
    expect(globalAyahNumber(2, 255, counts), 262);
    expect(globalAyahNumber(114, 6, counts), 6236);
    expect(
      quranAudioUrl(qaris.first, 2, 255, counts),
      'https://cdn.islamic.network/quran/audio/128/ar.alafasy/262.mp3',
    );
    expect(
      qaris.map((q) => q.edition),
      containsAll(['ar.alafasy', 'ar.husary', 'ar.mahermuaiqly']),
    );
    expect(() => globalAyahNumber(2, 287, counts), throwsArgumentError);
  });

  test('player advances ayah then surah, respects autoplay off', () async {
    final fake = FakeBackend();
    final player = QuranAudioPlayer(ayahCounts: counts, backend: fake);
    await player.playSurah(112);
    expect(player.surah, 112);
    expect(player.ayah, 1);
    expect(player.playing, isTrue);
    fake.eventsC.add(QuranAudioEvent.completed);
    await Future<void>.delayed(Duration.zero);
    expect(player.ayah, 2);
    // Jump to last ayah, complete -> next surah (autoplay on).
    await player.playAyah(112, 4);
    fake.eventsC.add(QuranAudioEvent.completed);
    await Future<void>.delayed(Duration.zero);
    expect(player.surah, 113);
    expect(player.ayah, 1);
    // Autoplay off: stops at surah end.
    player.autoplayNextSurah = false;
    await player.playAyah(113, 5);
    fake.eventsC.add(QuranAudioEvent.completed);
    await Future<void>.delayed(Duration.zero);
    expect(player.active, isFalse);
    player.dispose();
  });

  test(
    'next/previous cross surah boundaries, error state, qari switch',
    () async {
      final fake = FakeBackend();
      final player = QuranAudioPlayer(ayahCounts: counts, backend: fake);
      await player.playAyah(1, 7);
      await player.next();
      expect((player.surah, player.ayah), (2, 1));
      await player.previous();
      expect((player.surah, player.ayah), (1, 7));
      await player.setQari(qariById('husary'));
      expect(fake.loaded.last, contains('ar.husary/7.mp3'));
      fake.failLoad = true;
      await player.playAyah(1, 1);
      expect(player.hasError, isTrue);
      expect(player.playing, isFalse);
      player.dispose();
    },
  );

  test('no TTS anywhere in lib or pubspec', () {
    final lib = Directory('lib');
    for (final f in lib.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync().toLowerCase();
      expect(text.contains('flutter_tts'), isFalse, reason: f.path);
      expect(text.contains('text-to-speech'), isFalse, reason: f.path);
    }
    expect(
      File('pubspec.yaml').readAsStringSync().contains('flutter_tts'),
      isFalse,
    );
  });
}
