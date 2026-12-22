import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// A real qari recitation edition on the Islamic Network CDN.
/// Verified 2026-12-22: ayah 1 and 6236 return HTTP 200 audio/mpeg
/// for every edition listed here.
class Qari {
  final String id;
  final String edition;
  final String nameBn;
  final String nameEn;
  const Qari(this.id, this.edition, this.nameBn, this.nameEn);
}

const qaris = <Qari>[
  Qari(
    'alafasy',
    'ar.alafasy',
    'মিশারি রশিদ আল-আফাসি',
    'Mishary Rashid Alafasy',
  ),
  Qari(
    'husary',
    'ar.husary',
    'মাহমুদ খলিল আল-হুসারি',
    'Mahmoud Khalil Al-Husary',
  ),
  Qari(
    'mahermuaiqly',
    'ar.mahermuaiqly',
    'মাহের আল-মুয়াইকলি',
    'Maher Al Muaiqly',
  ),
];

Qari qariById(String id) =>
    qaris.firstWhere((q) => q.id == id, orElse: () => qaris.first);

/// Global ayah number (1..6236) for [surah]:[ayah], given the ayah
/// count of every surah in order. Throws [ArgumentError] out of range.
int globalAyahNumber(int surah, int ayah, List<int> ayahCounts) {
  if (surah < 1 || surah > ayahCounts.length) {
    throw ArgumentError.value(surah, 'surah');
  }
  if (ayah < 1 || ayah > ayahCounts[surah - 1]) {
    throw ArgumentError.value(ayah, 'ayah');
  }
  var total = ayah;
  for (var i = 0; i < surah - 1; i++) {
    total += ayahCounts[i];
  }
  return total;
}

String quranAudioUrl(Qari qari, int surah, int ayah, List<int> ayahCounts) {
  final n = globalAyahNumber(surah, ayah, ayahCounts);
  return 'https://cdn.islamic.network/quran/audio/128/${qari.edition}/$n.mp3';
}

enum QuranAudioEvent { completed, error }

/// Playback backend, abstracted so the advance logic is unit-testable
/// with a fake (no platform player in tests).
abstract class QuranAudioBackend {
  Stream<QuranAudioEvent> get events;
  Stream<Duration> get position;
  Stream<Duration?> get duration;
  Stream<bool> get buffering;
  Future<void> load(String url);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> dispose();
}

class JustAudioBackend implements QuranAudioBackend {
  final _player = AudioPlayer();
  final _events = StreamController<QuranAudioEvent>.broadcast();
  late final StreamSubscription<PlayerState> _sub;

  JustAudioBackend() {
    _sub = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _events.add(QuranAudioEvent.completed);
      }
    }, onError: (_) => _events.add(QuranAudioEvent.error));
  }

  @override
  Stream<QuranAudioEvent> get events => _events.stream;
  @override
  Stream<Duration> get position => _player.positionStream;
  @override
  Stream<Duration?> get duration => _player.durationStream;
  @override
  Stream<bool> get buffering => _player.processingStateStream.map(
    (s) => s == ProcessingState.loading || s == ProcessingState.buffering,
  );

  @override
  Future<void> load(String url) => _player.setUrl(url);
  @override
  Future<void> play() => _player.play();
  @override
  Future<void> pause() => _player.pause();
  @override
  Future<void> stop() => _player.stop();
  @override
  Future<void> seek(Duration position) => _player.seek(position);
  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);
  @override
  Future<void> dispose() async {
    await _sub.cancel();
    await _events.close();
    await _player.dispose();
  }
}

/// Real per-ayah qari recitation streamed from the CDN (internet
/// needed). Auto-advances ayah by ayah; at a surah's end it moves to
/// the next surah only when [autoplayNextSurah] is on.
class QuranAudioPlayer extends ChangeNotifier {
  QuranAudioPlayer({required this.ayahCounts, QuranAudioBackend? backend})
    : _backend = backend ?? JustAudioBackend() {
    _subs = [
      _backend.events.listen(_onEvent),
      _backend.position.listen((p) {
        position = p;
        notifyListeners();
      }),
      _backend.duration.listen((d) {
        duration = d ?? Duration.zero;
        notifyListeners();
      }),
      _backend.buffering.listen((b) {
        buffering = b;
        notifyListeners();
      }),
    ];
  }

  /// App-wide player so the list, reader highlight and mini player
  /// all share one playback state. Set by the app on first use.
  static QuranAudioPlayer? instance;

  final List<int> ayahCounts;
  final QuranAudioBackend _backend;
  late final List<StreamSubscription<dynamic>> _subs;

  Qari qari = qaris.first;
  double speed = 1.0;
  bool autoplayNextSurah = true;

  int? surah;
  int ayah = 1;
  bool playing = false;
  bool buffering = false;
  bool hasError = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  int _token = 0;

  bool get active => surah != null;
  bool isPlayingSurah(int n) => surah == n && playing;
  bool isCurrentAyah(int s, int a) => surah == s && ayah == a;

  Future<void> playAyah(int s, int a) async {
    final token = ++_token;
    surah = s;
    ayah = a;
    hasError = false;
    buffering = true;
    position = Duration.zero;
    duration = Duration.zero;
    notifyListeners();
    try {
      await _backend.load(quranAudioUrl(qari, s, a, ayahCounts));
      if (token != _token) return;
      await _backend.setSpeed(speed);
      playing = true;
      notifyListeners();
      await _backend.play();
    } catch (_) {
      if (token != _token) return;
      playing = false;
      buffering = false;
      hasError = true;
      notifyListeners();
    }
  }

  Future<void> playSurah(int s) => playAyah(s, 1);

  /// Tap behaviour for a surah row: same surah toggles pause/resume,
  /// a different surah starts from its first ayah.
  Future<void> toggleSurah(int s) async {
    if (surah == s) {
      await togglePlayPause();
    } else {
      await playSurah(s);
    }
  }

  Future<void> toggleAyah(int s, int a) async {
    if (isCurrentAyah(s, a)) {
      await togglePlayPause();
    } else {
      await playAyah(s, a);
    }
  }

  Future<void> togglePlayPause() async {
    if (!active) return;
    if (playing) {
      playing = false;
      notifyListeners();
      await _backend.pause();
    } else if (hasError) {
      await playAyah(surah!, ayah);
    } else {
      playing = true;
      notifyListeners();
      await _backend.play();
    }
  }

  Future<void> stop() async {
    _token++;
    surah = null;
    ayah = 1;
    playing = false;
    buffering = false;
    hasError = false;
    position = Duration.zero;
    duration = Duration.zero;
    notifyListeners();
    await _backend.stop();
  }

  Future<void> next() async {
    if (!active) return;
    final s = surah!;
    if (ayah < ayahCounts[s - 1]) {
      await playAyah(s, ayah + 1);
    } else if (s < ayahCounts.length) {
      await playAyah(s + 1, 1);
    }
  }

  Future<void> previous() async {
    if (!active) return;
    final s = surah!;
    if (ayah > 1) {
      await playAyah(s, ayah - 1);
    } else if (s > 1) {
      await playAyah(s - 1, ayahCounts[s - 2]);
    }
  }

  Future<void> seek(Duration p) => _backend.seek(p);

  Future<void> setSpeed(double v) async {
    speed = v;
    notifyListeners();
    await _backend.setSpeed(v);
  }

  Future<void> setQari(Qari q) async {
    if (q.id == qari.id) return;
    qari = q;
    notifyListeners();
    if (active) await playAyah(surah!, ayah);
  }

  void _onEvent(QuranAudioEvent event) {
    if (!active) return;
    if (event == QuranAudioEvent.error) {
      playing = false;
      buffering = false;
      hasError = true;
      notifyListeners();
      return;
    }
    // Completed: advance to the next ayah, then the next surah when
    // autoplay is on; otherwise stop at the surah's end.
    final s = surah!;
    if (ayah < ayahCounts[s - 1]) {
      playAyah(s, ayah + 1);
    } else if (autoplayNextSurah && s < ayahCounts.length) {
      playAyah(s + 1, 1);
    } else {
      stop();
    }
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _backend.dispose();
    super.dispose();
  }
}
