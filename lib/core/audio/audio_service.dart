import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playCorrect() async {
    await _player.play(AssetSource('audio/correct.wav'));
  }

  static Future<void> playWrong() async {
    await _player.play(AssetSource('audio/wrong.wav'));
  }

  static Future<void> playLevelComplete() async {
    await _player.play(AssetSource('audio/level_increase.wav'));
  }

  static Future<void> playTimeUp() async {
    await _player.play(AssetSource('audio/time_up.wav'));
  }
}
