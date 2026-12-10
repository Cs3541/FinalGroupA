import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});

  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

  class _SoundsScreenState extends State<SoundsScreen> {
    final AudioPlayer _audioPlayer = AudioPlayer();
    String? _currentSound;


  Future<void> _playSound(String file) async {
    await _audioPlayer.stop();

    await _audioPlayer.setReleaseMode(ReleaseMode.loop,
      );

    await _audioPlayer.play(
      AssetSource('audio/$file'),
    );

    if (!mounted) return;

    setState(() {
      _currentSound = file;
    });
  }

  Future<void> _pauseSound() async {
    await _audioPlayer.pause();
  }

  Future<void> _resumeSound() async {
    await _audioPlayer.resume();
  }


  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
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

            if (_currentSound != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Playing: ${_currentSound!.replaceAll('.mp3', '').replaceAll('_', ' ')}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

            const SizedBox(height: 16),

            const Text(
              'Calming Sounds',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Card(
              child: ListTile(
                leading: const Icon(Icons.water_drop),
                title: const Text('Rain'),
                trailing: const Icon(Icons.play_arrow),
                onTap: () => _playSound('rain.mp3'),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.waves),
                title: const Text('Ocean'),
                trailing: const Icon(Icons.play_arrow),
                onTap: () => _playSound('ocean.mp3'),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Interview Motivation',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Card(
              child: ListTile(
                leading: const Icon(Icons.record_voice_over),
                title: const Text('Interview Pep Talk'),
                trailing: const Icon(Icons.play_arrow),
                onTap: () => _playSound('pep_talk.mp3'),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _pauseSound,
                  icon: const Icon(Icons.pause),
                  label: const Text('Pause'),
                ),

                const SizedBox(width: 12),

                ElevatedButton.icon(
                  onPressed: _resumeSound,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Resume'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}