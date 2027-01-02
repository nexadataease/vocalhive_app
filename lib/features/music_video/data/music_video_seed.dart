// DEMO DATA — replace when the music video endpoints are available.
import 'package:flutter/material.dart';

import '../domain/music_video.dart';

class VideoGenSeed {
  const VideoGenSeed._();

  static const _slate = (Color(0xFF1E293B), Color(0xFF475569));
  static const uploadArt = (Color(0xFF0B815A), Color(0xFF22C58B));
  static const uploadPoster = (Color(0xFF0B3FB5), Color(0xFF22C58B));

  static const neonNights = MusicTrack(
    id: 'm1',
    title: 'Neon Nights',
    source: TrackSource.studio,
    genre: 'Afrobeats',
    seconds: 168,
    made: 'Generated 2 h ago',
    art: (Color(0xFFF59E0B), Color(0xFF7C3AED)),
    poster: (Color(0xFF7C3AED), Color(0xFF1E40AF)),
  );
  static const lagosNights = MusicTrack(
    id: 'm2',
    title: 'Lagos Nights',
    source: TrackSource.studio,
    genre: 'Amapiano',
    seconds: 72,
    made: 'Generated yesterday',
    art: (Color(0xFF1E40AF), Color(0xFF0D9488)),
    poster: (Color(0xFF1E40AF), Color(0xFF0D7F8A)),
  );
  static const goldenHour = MusicTrack(
    id: 'm3',
    title: 'Golden Hour',
    source: TrackSource.studio,
    genre: 'R&B',
    seconds: 125,
    made: 'Generated 21 Dec',
    art: (Color(0xFFBE123C), Color(0xFFF59E0B)),
    poster: (Color(0xFFBE123C), Color(0xFFF59E0B)),
  );
  static const midnightVibes = MusicTrack(
    id: 'm4',
    title: 'Midnight Vibes',
    source: TrackSource.studio,
    genre: 'Afrobeats',
    seconds: 151,
    made: 'Generated 19 Dec',
    art: (Color(0xFF581C87), Color(0xFF2563EB)),
    poster: _slate,
  );

  static const tracks = [neonNights, lagosNights, goldenHour, midnightVibes];

  static const projects = [
    MusicTrack(
      id: 'p1',
      title: 'Untitled Project · Draft',
      source: TrackSource.project,
      genre: 'Lyrics + structure',
      seconds: 100,
      made: 'Edited 3 days ago',
      art: _slate,
      poster: _slate,
    ),
  ];

  /// Projects a finished video can be saved in: name and details.
  static const folders = [
    ('Neon Nights — Visuals', 'Music project · Afrobeats'),
  ];

  /// Ideas for the prompt. The first one is the hint in the empty box.
  static const ideas = [
    'Cinematic neon city street at night, smooth camera movement, high '
        'detail, realistic lighting.',
    'Golden sunset over a busy Lagos street, warm light, dancers in '
        'slow motion.',
    'Empty stage with blue smoke, one spotlight, the camera turns slowly '
        'around the singer.',
  ];
  static const backgroundIdea = 'Neon-lit wet street, light rain, slow dolly';

  static final jobs = <VideoJob>[
    VideoJob(
      id: 'MV-48213',
      providerTask: 'video-task-1436211',
      title: 'Neon Nights — Official Music Video',
      setup: const VideoSetup(track: neonNights),
      cost: 500,
      status: VideoStatus.completed,
      started: DateTime(2026, 12, 23, 14, 2),
      finished: DateTime(2026, 12, 23, 14, 6),
      isSample: true,
    ),
    VideoJob(
      id: 'MV-48209',
      providerTask: 'lyrics-task-1436187',
      title: 'Lagos Nights (Lyric Visual)',
      setup: const VideoSetup(
        track: lagosNights,
        kind: VideoKind.lyrics,
        rangeStart: 0,
        rangeEnd: 72,
      ),
      cost: 150,
      status: VideoStatus.completed,
      started: DateTime(2026, 12, 23, 11, 40),
      finished: DateTime(2026, 12, 23, 11, 43),
      isSample: true,
    ),
    VideoJob(
      id: 'MV-48212',
      providerTask: 'video-task-1436205',
      title: 'Golden Hour — Draft MV',
      setup: const VideoSetup(track: goldenHour),
      cost: 500,
      status: VideoStatus.processing,
      started: DateTime(2026, 12, 23, 14, 2),
      isSample: true,
    ),
    VideoJob(
      id: 'MV-48190',
      providerTask: 'video-task-1435970',
      title: 'Midnight Vibes — Visual',
      setup: const VideoSetup(track: midnightVibes),
      cost: 500,
      status: VideoStatus.failed,
      started: DateTime(2026, 12, 19, 14, 2),
      finished: DateTime(2026, 12, 19, 14, 5),
      errorCode: 'invalid_parameter',
      errorText: 'The requested duration is not supported by the selected '
          'model. Change the duration or pick another model.',
      isSample: true,
    ),
  ];
}
