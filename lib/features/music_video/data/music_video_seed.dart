// DEMO DATA — replace when backend endpoint is available.
// Music Video Generator M01-M24: music tracks, visual styles, aspect ratios, durations.

class MusicTrack {
  const MusicTrack(this.id, this.title, this.artist, this.duration);
  final String id;
  final String title;
  final String artist;
  final String duration;
}

class VideoGenSeed {
  const VideoGenSeed._();

  static const tracks = <MusicTrack>[
    MusicTrack('m1', 'Night Drive', 'DJ King Zino', '2:48'),
    MusicTrack('m2', 'Rise Up', 'Ada Vibes', '3:12'),
    MusicTrack('m3', 'Studio Harmony', 'Music Life', '2:05'),
    MusicTrack('m4', 'Golden Hour', 'Temi Sound', '3:30'),
  ];

  static const styles = <String>[
    'Cinematic',
    'Neon Live',
    'VR Stage',
    'Lyric Focus',
    'Retro Film',
  ];

  static const aspects = <String>['9:16', '16:9', '1:1'];

  static const durations = <int>[15, 30, 60];

  static const baseCost = 500;
  static const costPerSecond = 10;

  static int costFor(int durationSeconds) => baseCost + durationSeconds * costPerSecond;
}
