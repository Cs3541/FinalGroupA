enum SoundCategory {
  calming,
  motivation,
}

class SoundOption {
  const SoundOption({
    required this.title,
    required this.fileName,
    required this.category,
    this.loop = false,
  });

  final String title;
  final String fileName;
  final SoundCategory category;
  final bool loop;
}

class VideoOption {
  const VideoOption({
    required this.title,
    required this.videoId,
  });

  final String title;
  final String videoId;
}