// DEMO DATA — replace when backend endpoint is available.
// Vocal Studio S01-S56: features, templates, providers, library, beats, coin packs.
import 'package:flutter/material.dart';

class StudioFeature {
  const StudioFeature(this.code, this.label, this.icon, this.route, this.gradientKey);
  final String code;
  final String label;
  final IconData icon;
  final String route;
  final String gradientKey;
}

class StudioProject {
  const StudioProject(this.id, this.title, this.meta, this.kind, this.duration);
  final String id;
  final String title;
  final String meta;
  final String kind;
  final String duration;
}

class StudioSeed {
  const StudioSeed._();

  /// S01 feature grid in frame 197:5649 order.
  static const features = <StudioFeature>[
    StudioFeature('S03', 'Songwriting', Icons.edit_note, '/studio/songwriting', 'blue'),
    StudioFeature('S10', 'Lyrics Generator', Icons.text_fields, '/studio/lyrics', 'navy'),
    StudioFeature('S16', 'Music Generation', Icons.music_note, '/studio/generation', 'orange'),
    StudioFeature('S24', 'Voice Studio', Icons.record_voice_over, '/studio/voice', 'green'),
    StudioFeature('S55', 'Beat Generation', Icons.graphic_eq, '/studio/beat', 'navy'),
    StudioFeature('S40', 'Mastering', Icons.tune, '/studio/mastering', 'blue'),
    StudioFeature('S43', 'My Studio Library', Icons.library_music, '/studio/library', 'orange'),
    StudioFeature('S46', 'Studio Wallet', Icons.account_balance_wallet, '/studio/wallet', 'green'),
    StudioFeature('S50', 'Publish', Icons.publish, '/studio/publish', 'blue'),
    StudioFeature('D01', 'Distribution', Icons.public, '/distribution', 'navy'),
  ];

  static const templates = <(String, String, String)>[
    ('Love Song', 'Heartfelt ballad', 'S05'),
    ('Hip-Hop & Drill', 'Street energy', 'S05'),
    ('Gospel Praise', 'Uplifting worship', 'S05'),
    ('Party Anthem', 'High-energy club', 'S05'),
  ];

  static const styles = <String>['Afrobeat', 'Pop', 'R&B', 'Gospel', 'Hip-Hop', 'Amapiano', 'Highlife'];
  static const tones = <String>['Uplifting', 'Romantic', 'Energetic', 'Melancholic', 'Playful', 'Inspirational'];

  static const songStructure = <(String, String)>[
    ('Intro', 'Set the mood with a short hook'),
    ('Verse 1', 'Tell the first part of the story'),
    ('Pre-Chorus', 'Build tension'),
    ('Chorus', 'Main message and hook'),
    ('Verse 2', 'Add a new detail'),
    ('Bridge', 'Change the angle'),
    ('Chorus', 'Repeat the hook'),
    ('Outro', 'Close the song'),
  ];

  static const providers = <(String, String, bool)>[
    ('Mureka', 'Active · Hooks, vocals and full songs', true),
    ('Suno', 'Awaiting access · Not available in this build', false),
  ];

  static const lyricsTemplates = <String, List<String>>{
    'Love Song': [
      'You walked in like the morning light,',
      'Every heartbeat found its beat tonight,',
      'Hold my hand and let the world go still,',
      'You are the melody I always will.',
      'Oh, we are fire in the quiet night,',
      'Two hearts dancing under city lights,',
      'Sing it loud and let the whole world know,',
      'Stay with me and never let me go.',
    ],
    'Gospel Praise': [
      'Morning breaks and mercy finds my soul,',
      'Every chain is broken, I am whole,',
      'Lift my voice to heaven above,',
      'Sing of mercy, sing of endless love.',
      'Hallelujah, let the praises rise,',
      'Hope is shining through the open skies,',
      'With every breath I give you all the glory,',
      'You write the ending of my story.',
    ],
    'default': [
      'Turn the lights down, feel the bassline rise,',
      'Every dream is dancing in our eyes,',
      'From the city streets to the open sky,',
      'Take my hand and let the moment fly.',
      'We keep moving, we keep moving on,',
      'Every heartbeat becomes a song,',
      'Raise your voice and let the whole world hear,',
      'The future starts right here.',
    ],
  };

  static const library = <StudioProject>[
    StudioProject('p1', 'Rise Up', 'Ada Vibes · Afro-soul', 'Song', '3:12'),
    StudioProject('p2', 'Night Drive', 'DJ King Zino · Afrobeat', 'Song', '2:48'),
    StudioProject('p3', 'Studio Harmony', 'Music Life · R&B', 'Draft', '2:05'),
    StudioProject('p4', 'Golden Hour', 'Temi Sound · Gospel', 'Mastered', '3:30'),
  ];

  static const beats = <StudioProject>[
    StudioProject('b1', 'Afrobeat Bounce', '104 BPM · Amapiano drums', 'Beat', '0:30'),
    StudioProject('b2', 'Night Groove', '118 BPM · Deep house', 'Beat', '0:30'),
    StudioProject('b3', 'Street Drill', '140 BPM · Drill kit', 'Beat', '0:30'),
  ];

  static const voiceProfiles = <(String, String, String)>[
    ('My Voice', 'Ready', 'Created Dec 20, 2026'),
  ];

  static const coinPacks = <(int, num)>[
    (500, 50000),
    (1200, 120000),
    (2500, 250000),
    (6000, 600000),
  ];

  static const lyricsCost = 100;
  static const beatCost = 300;
  static const masteringCost = 400;
}
