import 'package:get/get.dart';
import '../../data/repositories/game_repository.dart';

class SettingsController extends GetxController {
  final GameRepository _repository;

  SettingsController(this._repository);

  final _soundEnabled = true.obs;
  final _musicEnabled = true.obs;

  bool get soundEnabled => _soundEnabled.value;
  bool get musicEnabled => _musicEnabled.value;

  @override
  void onInit() {
    super.onInit();
    _soundEnabled.value = _repository.getSoundEnabled();
    _musicEnabled.value = _repository.getMusicEnabled();
  }

  Future<void> toggleSound() async {
    _soundEnabled.value = !_soundEnabled.value;
    await _repository.saveSoundEnabled(_soundEnabled.value);
  }

  Future<void> toggleMusic() async {
    _musicEnabled.value = !_musicEnabled.value;
    await _repository.saveMusicEnabled(_musicEnabled.value);
  }
}
