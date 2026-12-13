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

enum MotivationType {
  audio,
  youtube,
}

class MotivationOption {
  const MotivationOption({
    required this.title,
    required this.source,
    required this.type,
  });

  final String title;

  // MP3 filename OR YouTube video ID
  final String source;

  final MotivationType type;
}