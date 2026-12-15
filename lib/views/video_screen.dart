import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'profile_screen.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late YoutubePlayerController _controller;

  final Map<String, String> _videos = {
    'Interview Tips': 'sQweshdUWdI',
    'Tech Career Tier List': 'PjIfXbcQnd4',
    'Software Engineering Interview Example': '1qw5ITr3k9E',
    'Common Interview Questions': 'GFBDd1zm8u4',
  };

  late String _selectedTitle;

  @override
  void initState() {
    super.initState();
    _selectedTitle = _videos.keys.first;
    _controller = YoutubePlayerController.fromVideoId(
      videoId: _videos[_selectedTitle]!,
      autoPlay: false,
      params: const YoutubePlayerParams(
        mute: false,
      ),
    );
  }

  void _onVideoChanged(String? newTitle) {
    if (newTitle == null || newTitle == _selectedTitle) return;
    setState(() {
      _selectedTitle = newTitle;
    });
    _controller.loadVideoById(videoId: _videos[newTitle]!);
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme; 
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: const Text("Videos"),
        actions: [IconButton(
                icon: const Icon(Icons.account_circle),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileScreen()),
                ),
              ),],
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            YoutubePlayer(controller: _controller),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedTitle,
                items: _videos.keys.map((String title) {
                  return DropdownMenuItem<String>(
                    value: title,
                    child: Text(title),
                  );
                }).toList(),
                onChanged: _onVideoChanged,
              ),
            ),
            
            
          ],
        ),
      ),
    );
  }
}
