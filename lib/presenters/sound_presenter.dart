import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../models/sound_model.dart';

class SoundPresenter extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();

  SoundOption? _currentSound;
  bool _isPaused = false;

  SoundOption? get currentSound => _currentSound;
  bool get isPaused => _isPaused;

  final List<SoundOption> sounds = const [
    SoundOption(
      title: 'Rain',
      fileName: 'rain.mp3',
      category: SoundCategory.calming,
      loop: true,
    ),

    SoundOption(
      title: 'Ocean',
      fileName: 'ocean.mp3',
      category: SoundCategory.calming,
      loop: true,
    ),

    SoundOption(
      title: 'White Noise',
      fileName: 'white_noise.mp3',
      category: SoundCategory.calming,
      loop: true,
    ),

    SoundOption(
      title: 'Brown Noise',
      fileName: 'brown_noise.mp3',
      category: SoundCategory.calming,
      loop: true,
    ),
  ];

  final List<MotivationOption> motivationOptions = const [
    MotivationOption(
      title: '15 Minute Confidence Boost',
      source: '15_minutes_of_confidence.mp3',
      type: MotivationType.audio,
    ),

    MotivationOption(
      title: 'Before Your Interview',
      source: 'DzbFBgGUGdU',
      type: MotivationType.youtube,
      //https://youtu.be/DzbFBgGUGdU?si=_lBqWPcbXtYli3iq
    ),

    MotivationOption(
      title: 'Get Hired Interview Tips',
      source: '0siE31sqz0Q',
      type: MotivationType.youtube,
      //https://youtu.be/0siE31sqz0Q?si=1KOiFQvgb0SAA0uT
    ),

    MotivationOption(
      title: 'Interview Pump Up',
      source: 'oYwS1vEiF38',
      type: MotivationType.youtube,
      //https://youtu.be/oYwS1vEiF38?si=-60tFs015Sxu08vO
    ),
  ];

  Future<void> playMotivationAudio(
    MotivationOption option,
  ) async {
    if (option.type != MotivationType.audio) {
      return;
    }

    await _audioPlayer.stop();

    await _audioPlayer.setReleaseMode(
      ReleaseMode.release,
    );

    await _audioPlayer.play(
      AssetSource(
        'audio/${option.source}',
      ),
    );

    _currentSound = SoundOption(
      title: option.title,
      fileName: option.source,
      category: SoundCategory.motivation,
      loop: false,
    );

    _isPaused = false;

    notifyListeners();
  }


  List<SoundOption> get calmingSounds {
    return sounds
        .where(
          (sound) => sound.category == SoundCategory.calming,
        )
        .toList();
  }

  List<SoundOption> get motivationSounds {
    return sounds
        .where(
          (sound) => sound.category == SoundCategory.motivation,
        )
        .toList();
  }

  Future<void> playSound(SoundOption sound) async {
    await _audioPlayer.stop();

    await _audioPlayer.setReleaseMode(
      sound.loop
          ? ReleaseMode.loop
          : ReleaseMode.release,
    );

    await _audioPlayer.play(
      AssetSource(
        'audio/${sound.fileName}',
      ),
    );

    _currentSound = sound;
    _isPaused = false;

    notifyListeners();
  }

  Future<void> pauseSound() async {
    if (_currentSound == null) return;

    await _audioPlayer.pause();

    _isPaused = true;

    notifyListeners();
  }

  Future<void> resumeSound() async {
    if (_currentSound == null) return;

    await _audioPlayer.resume();

    _isPaused = false;

    notifyListeners();
  }

  Future<void> stopSound() async {
    await _audioPlayer.stop();

    _currentSound = null;
    _isPaused = false;

    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}