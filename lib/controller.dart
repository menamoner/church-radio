import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'channels.dart';

const remoteListUrl =
    'https://raw.githubusercontent.com/menamoner/church-radio/main/stations.json';

class Ctl extends ChangeNotifier {
  Ctl._();
  static final Ctl I = Ctl._();

  final AudioPlayer player = AudioPlayer();
  List<Channel> channels = List.of(builtinChannels);
  int current = 0;
  bool playing = false;
  bool loading = false;
  String? message;
  double volume = 1.0;
  DateTime? sleepAt;
  Timer? _sleepTimer;
  Timer? _ticker;
  Timer? _retry;
  int _fails = 0;
  SharedPreferences? _sp;

  Channel get cur => channels[current];

  Future<void> init() async {
    _sp = await SharedPreferences.getInstance();
    await _loadChannels();
    current = (_sp!.getInt('last') ?? 0).clamp(0, channels.length - 1);
    volume = (_sp!.getDouble('vol') ?? 1.0).clamp(0.1, 1.0);
    await player.setVolume(volume);
    await _buildSource(current);

    player.playerStateStream.listen((s) {
      playing = s.playing;
      loading = s.processingState == ProcessingState.loading ||
          s.processingState == ProcessingState.buffering;
      if (s.playing && s.processingState == ProcessingState.ready) {
        _fails = 0;
        message = null;
      }
      notifyListeners();
    });
    player.currentIndexStream.listen((i) {
      if (i != null && i != current && i < channels.length) {
        current = i;
        _sp?.setInt('last', i);
        notifyListeners();
      }
    });
    player.playbackEventStream.listen((_) {}, onError: (Object e, StackTrace st) {
      _onError();
    });
  }

  Future<void> _loadChannels() async {
    final cached = _sp!.getString('list');
    if (cached != null) _apply(cached);
    try {
      final r = await http
          .get(Uri.parse(remoteListUrl))
          .timeout(const Duration(seconds: 5));
      if (r.statusCode == 200 && _apply(utf8.decode(r.bodyBytes))) {
        await _sp!.setString('list', utf8.decode(r.bodyBytes));
      }
    } catch (_) {}
  }

  bool _apply(String body) {
    try {
      final j = jsonDecode(body);
      final list = (j['channels'] as List)
          .map(Channel.fromJson)
          .whereType<Channel>()
          .toList();
      if (list.isEmpty) return false;
      channels = list;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _buildSource(int index) async {
    final src = ConcatenatingAudioSource(
      children: [
        for (final c in channels)
          AudioSource.uri(Uri.parse(c.url),
              tag: MediaItem(
                id: c.id,
                title: c.name,
                album: c.tv ? 'قناة (صوت فقط)' : 'راديو الكنيسة',
              )),
      ],
    );
    try {
      await player.setAudioSource(src,
          initialIndex: index, initialPosition: Duration.zero, preload: false);
    } catch (_) {}
  }

  Future<void> playIndex(int i) async {
    _retry?.cancel();
    message = null;
    current = i;
    _sp?.setInt('last', i);
    notifyListeners();
    try {
      await player.seek(Duration.zero, index: i);
      unawaited(player.play());
    } catch (_) {
      _onError();
    }
  }

  Future<void> toggle() async {
    if (player.playing) {
      await player.pause();
    } else {
      _retry?.cancel();
      message = null;
      unawaited(player.play());
    }
  }

  Future<void> next() => playIndex((current + 1) % channels.length);
  Future<void> prev() =>
      playIndex((current - 1 + channels.length) % channels.length);

  void _onError() {
    _fails++;
    if (_fails >= channels.length) {
      message = 'مفيش قناة شغالة دلوقتي. اتأكدي إن النت شغال.';
      player.pause();
      notifyListeners();
      return;
    }
    message = 'القناة دي مش شغالة دلوقتي، بجرّب اللي بعدها...';
    notifyListeners();
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 3), () => next());
  }

  Future<void> volUp() => _setVol(volume + 0.15);
  Future<void> volDown() => _setVol(volume - 0.15);
  Future<void> _setVol(double v) async {
    volume = v.clamp(0.1, 1.0);
    await player.setVolume(volume);
    await _sp?.setDouble('vol', volume);
    notifyListeners();
  }

  void setSleep(Duration? d) {
    _sleepTimer?.cancel();
    _ticker?.cancel();
    if (d == null) {
      sleepAt = null;
    } else {
      sleepAt = DateTime.now().add(d);
      _sleepTimer = Timer(d, () {
        player.pause();
        sleepAt = null;
        _ticker?.cancel();
        notifyListeners();
      });
      _ticker = Timer.periodic(const Duration(seconds: 30), (_) => notifyListeners());
    }
    notifyListeners();
  }

  int get sleepMinutesLeft =>
      sleepAt == null ? 0 : (sleepAt!.difference(DateTime.now()).inSeconds / 60).ceil();
}
