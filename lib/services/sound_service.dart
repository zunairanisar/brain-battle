import 'package:audioplayers/audioplayers.dart';
import 'package:brain_battle/services/storage_service.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playCorrect() async {
    final storage = await StorageService.init();
    if (storage.isSoundEnabled()) {
      await _player.stop();
      await _player.play(AssetSource('sounds/correct.mp3'));
    }
  }

  static Future<void> playWrong() async {
    final storage = await StorageService.init();
    if (storage.isSoundEnabled()) {
      await _player.stop();
      await _player.play(AssetSource('sounds/wrong.mp3'));
    }
  }
}