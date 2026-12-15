import 'package:flutter/material.dart';
import '../presenters/sound_presenter.dart';
import '../models/sound_model.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'profile_screen.dart';

class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});

  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

  class _SoundsScreenState extends State<SoundsScreen> {
    final SoundPresenter _soundPresenter = SoundPresenter();
    MotivationOption? _selectedMotivation;

    late final YoutubePlayerController _youtubeController;

  @override
    void initState() {
      super.initState();

      _soundPresenter.addListener(_updateScreen);

      _youtubeController = YoutubePlayerController(
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
      ),
    );
  }

  void _updateScreen() {
    if (!mounted) return;

    setState(() {});
  }

    @override
  void dispose() {
    _soundPresenter.removeListener(_updateScreen);
    _soundPresenter.dispose();
    _youtubeController.close();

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
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interview Sounds'),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        actions: [IconButton(
                icon: const Icon(Icons.account_circle),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileScreen()),
                ),
              ),],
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

            // current song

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
                  icon = Icons.graphic_eq;
                }

                if (sound.title == 'Brown Noise') {
                  icon = Icons.grain;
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

            const Text(
              'Choose a motivational track:',
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<MotivationOption>(
              value: _selectedMotivation,
              decoration: const InputDecoration(
                labelText: 'Choose Pep Talk',
                border: OutlineInputBorder(),
              ),
              items: _soundPresenter.motivationOptions.map(
                (option) => DropdownMenuItem<MotivationOption>(
                    value: option,
                    child: Row(mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          option.type == MotivationType.audio
                              ? Icons.headphones
                              : Icons.smart_display,
                          size: 20,
                        ),

                        const SizedBox(width: 8),

                        Text(option.title),
                        
                      ],
                    ),
                  ),
              ).toList(),

              onChanged: (option) async {
                if (option == null) return;
                setState(() {
                  _selectedMotivation = option;
                });

                if (option.type == MotivationType.audio) {
                  await _soundPresenter.stopSound();
                } else {
                  await _soundPresenter.stopSound();

                  _youtubeController.loadVideoById(
                    videoId: option.source,
                  );
                }
              },
            ),

            const SizedBox(height: 16),

              if (_selectedMotivation?.type ==
                  MotivationType.youtube)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: YoutubePlayer(
                      controller: _youtubeController,
                    ),
                  ),


            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: _selectedMotivation == null
                  ? null
                  : () async{

                      final option = _selectedMotivation!;

                      if (option.type == MotivationType.audio) {
                        await _soundPresenter.playMotivationAudio(
                        option,
                        );
                      } else {
                        await _soundPresenter.stopSound();

                        _youtubeController.loadVideoById(
                          videoId: option.source,
                        );
                      }
                    },
              icon:  Icon(
                _selectedMotivation?.type == MotivationType.youtube
                  ? Icons.smart_display
                  : Icons.play_arrow,
              ),
              label: Text(
                _selectedMotivation?.type == MotivationType.youtube
                    ? 'Play Video'
                    : 'Play Motivation',
              ),
            ),

            const SizedBox(height: 24),

            // Audio controls
            const Text(
              'Audio Controls',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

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