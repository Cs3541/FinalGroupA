import 'package:flutter/material.dart';
import '../presenters/sound_presenter.dart';
import '../models/sound_model.dart';

class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});

  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

  class _SoundsScreenState extends State<SoundsScreen> {
    final SoundPresenter _soundPresenter = SoundPresenter();

  @override
    void initState() {
      super.initState();

      _soundPresenter.addListener(_updateScreen);
  }

  void _updateScreen() {
    if (!mounted) return;

    setState(() {});
  }

    @override
  void dispose() {
    _soundPresenter.removeListener(_updateScreen);
    _soundPresenter.dispose();

    super.dispose();
  }

  Widget _buildSoundCard(
    SoundOption sound,
    IconData icon,
  ) {
    final isCurrent =
        _soundPresenter.currentSound?.fileName ==
            sound.fileName;

    return Card(
      child: ListTile(
        leading: Icon(icon),

        title: Text(sound.title),

        subtitle: isCurrent
            ? Text(
                _soundPresenter.isPaused
                    ? 'Paused'
                    : 'Playing',
              )
            : null,

        trailing: Icon(
          isCurrent && !_soundPresenter.isPaused
              ? Icons.volume_up
              : Icons.play_arrow,
        ),

        onTap: () {
          _soundPresenter.playSound(sound);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interview Sounds'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Prepare for your interview',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Choose calming audio or a motivational pep talk before your interview.',
            ),

            const SizedBox(height: 24),

            if (_soundPresenter.currentSound != null)
              Card(
                child: Column(
                    children: [
                      const Icon(
                        Icons.headphones,
                        size: 36,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        _soundPresenter.isPaused
                            ? 'Paused'
                            : 'Now Playing',
                        style: const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                    ),

            const SizedBox(height: 4),

            Text(
              _soundPresenter
                .currentSound!
                .title,
              style: const TextStyle(
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),

  const SizedBox(height: 20),

  const Text(
              'Calming Sounds',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            ..._soundPresenter.calmingSounds.map(
              (sound) {
                IconData icon =
                    Icons.music_note;

                if (sound.title == 'Rain') {
                  icon = Icons.water_drop;
                }

                if (sound.title == 'Ocean') {
                  icon = Icons.waves;
                }

                if (sound.title == 'White Noise') {
                  icon = Icons.water_drop;
                }

                if (sound.title == 'Brown Noise') {
                  icon = Icons.waves;
                }

                return _buildSoundCard(
                  sound,
                  icon,
                );
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'Interview Motivation',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            ..._soundPresenter.motivationSounds.map(
              (sound) => _buildSoundCard(
                sound,
                Icons.record_voice_over,
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _soundPresenter.currentSound ==
                              null
                          ? null
                          : _soundPresenter.isPaused
                          ? _soundPresenter.resumeSound
                          : _soundPresenter.pauseSound,

                  icon: Icon(
                    _soundPresenter.isPaused
                        ? Icons.play_arrow
                        : Icons.pause,
                  ),

                  label: Text(
                    _soundPresenter.isPaused
                        ? 'Resume'
                        : 'Pause',
                  ),
                ),

                const SizedBox(width: 12),

                ElevatedButton.icon(
                  onPressed: _soundPresenter.currentSound ==
                              null
                          ? null
                          : _soundPresenter.stopSound,

                  icon:
                      const Icon(Icons.stop),

                  label:
                      const Text('Stop'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}