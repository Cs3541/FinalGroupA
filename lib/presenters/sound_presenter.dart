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

    SoundOption(
      title: 'Interview Pep Talk',
      fileName: 'pep_talk.mp3',
      category: SoundCategory.motivation,
      loop: false,
    ),

    SoundOption(
    title: '15 Minutes of Motivation',
    fileName: '15_minutes_of_motivation.mp3',
    category: SoundCategory.motivation,
    loop: false,
  ),

  SoundOption(
    title: 'Motivation 2',
    fileName: 'motivational_2.mp3',
    category: SoundCategory.motivation,
    loop: false,
  ),

  SoundOption(
    title: 'Motivation 3',
    fileName: 'motivational_3.mp3',
    category: SoundCategory.motivation,
    loop: false,
  ),
  ];

  final List<MotivationOption> motivationOptions = const [
    MotivationOption(
      title: '15 Minute Confidence Boost',
      source: '15_minutes_of_motivation.mp3',
      type: MotivationType.audio,
    ),

    MotivationOption(
      title: 'Interview Motivation',
      source: 'YOUTUBE_VIDEO_ID_1',
      type: MotivationType.youtube,
    ),

    MotivationOption(
      title: 'Calm Your Interview Nerves',
      source: 'YOUTUBE_VIDEO_ID_2',
      type: MotivationType.youtube,
    ),

    MotivationOption(
      title: 'Interview Confidence Pep Talk',
      source: 'YOUTUBE_VIDEO_ID_3',
      type: MotivationType.youtube,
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