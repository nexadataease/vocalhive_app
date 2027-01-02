// Music Video Generator models (M01 to M20 in Figma).
import 'package:flutter/material.dart';

/// 168 -> "2:48".
String videoClock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// "2:48" -> 168. Null when the text is not a time.
int? parseVideoClock(String text) {
  final match = RegExp(r'^(\d{1,2}):([0-5]\d)$').firstMatch(text.trim());
  if (match == null) return null;
  return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "14:02".
String videoTime(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

/// "23 Dec 2026".
String videoDate(DateTime t) => '${t.day} ${_months[t.month - 1]} ${t.year}';

/// "23 Dec 2026 · 14:06".
String videoDateTime(DateTime t) => '${videoDate(t)} · ${videoTime(t)}';

/// True for a full http or https address.
bool isPublicUrl(String text) {
  final uri = Uri.tryParse(text.trim());
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.contains('.');
}

/// Two colours of a cover or poster: bottom left, then top right.
typedef VideoColors = (Color, Color);

enum TrackSource { studio, project, upload, url }

/// Music for the video.
class MusicTrack {
  const MusicTrack({
    required this.id,
    required this.title,
    required this.source,
    required this.art,
    required this.poster,
    this.genre = '',
    this.seconds,
    this.made = '',
    this.path = '',
  });

  final String id;
  final String title;
  final TrackSource source;
  final VideoColors art;
  final VideoColors poster;
  final String genre;

  /// Null when the length is not known, as for an upload or a web address.
  final int? seconds;

  /// "Generated 2 h ago".
  final String made;

  /// File or web address of an upload.
  final String path;

  String get length => seconds == null ? '' : videoClock(seconds!);

  String get sourceName => switch (source) {
        TrackSource.studio => 'Studio song',
        TrackSource.project => 'Saved project',
        TrackSource.upload => 'Uploaded audio',
        TrackSource.url => 'Audio URL',
      };

  /// "Neon Nights · 2:48".
  String get titleAndLength => length.isEmpty ? title : '$title · $length';
}

enum VideoKind { music, lyrics }

enum VideoModel {
  seedance25('Seedance 2.5', '480p · 720p · MP4 / MOV', ['480p', '720p']),
  seedance20(
    'Seedance 2.0',
    'Up to 1080p, 4K · priority 0–9',
    ['480p', '720p', '1080p', '4K'],
  ),
  seedance20Fast('Seedance 2.0 Fast', 'Faster · 480p, 720p', ['480p', '720p']),
  seedance20Mini(
    'Seedance 2.0 Mini',
    'Lowest cost · 480p, 720p',
    ['480p', '720p'],
  );

  const VideoModel(this.label, this.details, this.resolutions);
  final String label;
  final String details;
  final List<String> resolutions;

  /// MOV files and a reference video are for Seedance 2.5 only.
  bool get isNewest => this == VideoModel.seedance25;
}

/// Pictures that can go with a request.
enum ImageRole {
  firstFrame('First frame'),
  lastFrame('Last frame'),
  reference('Reference image'),
  cover('Cover image'),
  background('Background image');

  const ImageRole(this.label);
  final String label;
}

/// Everything the person chose. A change makes a new object.
class VideoSetup {
  const VideoSetup({
    required this.track,
    this.kind = VideoKind.music,
    this.clip,
    this.prompt = '',
    this.background = '',
    this.images = const {},
    this.character = '',
    this.lipSync = true,
    this.referenceVideo = '',
    this.model = VideoModel.seedance25,
    this.ratio = '9:16',
    this.resolution = '720p',
    this.seconds = 10,
    this.format = 'MP4',
    this.subtitles = true,
    this.audio = true,
    this.watermark = false,
    this.layout = 2,
    this.lyricsTitle,
    this.lyricsRatio = '9:16',
    this.byRows = false,
    this.rangeStart = 12,
    this.rangeEnd = 42,
    this.showAuthor = true,
  });

  static const ratios = ['16:9', '9:16', '4:3', '3:4', '1:1', '21:9', 'Auto'];
  static const allResolutions = ['480p', '720p', '1080p', '4K'];
  static const lengths = [5, 8, 10, 15];
  static const lyricsRatios = ['9:16', '16:9', '3:4', '4:3'];
  static const layouts = 7;
  static const promptLimit = 1000;

  final MusicTrack track;
  final VideoKind kind;

  /// Start and end in seconds. Null for the full track.
  final (int, int)? clip;
  final String prompt;
  final String background;

  /// Photo paths by role.
  final Map<ImageRole, String> images;

  /// Public address of the character picture, or empty.
  final String character;
  final bool lipSync;
  final String referenceVideo;
  final VideoModel model;
  final String ratio;
  final String resolution;
  final int seconds;
  final String format;
  final bool subtitles;
  final bool audio;
  final bool watermark;

  // Lyrics video (M07).
  final int layout;

  /// Null until the person types a title.
  final String? lyricsTitle;
  final String lyricsRatio;

  /// True: the range is in lyric rows. False: in seconds.
  final bool byRows;
  final int rangeStart;
  final int rangeEnd;
  final bool showAuthor;

  bool get isLyrics => kind == VideoKind.lyrics;

  /// The API field is lyrics_title.
  String get lyricsHeading => lyricsTitle ?? '${track.title} (Lyrics Video)';

  /// "Neon Nights — Music Video".
  String get orderName =>
      '${track.title} — ${isLyrics ? 'Lyrics Video' : 'Music Video'}';

  String get audioText => audio ? 'audio on' : 'no audio';

  /// "Seedance 2.5 · 9:16 · 720p · 10 s".
  String get shortLine => isLyrics
      ? 'layout_$layout · $lyricsRatio'
      : '${model.label} · $ratio · $resolution · $seconds s';

  VideoSetup copyWith({
    MusicTrack? track,
    VideoKind? kind,
    (int, int)? clip,
    bool fullTrack = false,
    String? prompt,
    String? background,
    Map<ImageRole, String>? images,
    String? character,
    bool? lipSync,
    String? referenceVideo,
    VideoModel? model,
    String? ratio,
    String? resolution,
    int? seconds,
    String? format,
    bool? subtitles,
    bool? audio,
    bool? watermark,
    int? layout,
    String? lyricsTitle,
    String? lyricsRatio,
    bool? byRows,
    int? rangeStart,
    int? rangeEnd,
    bool? showAuthor,
  }) =>
      VideoSetup(
        track: track ?? this.track,
        kind: kind ?? this.kind,
        clip: fullTrack ? null : clip ?? this.clip,
        prompt: prompt ?? this.prompt,
        background: background ?? this.background,
        images: images ?? this.images,
        character: character ?? this.character,
        lipSync: lipSync ?? this.lipSync,
        referenceVideo: referenceVideo ?? this.referenceVideo,
        model: model ?? this.model,
        ratio: ratio ?? this.ratio,
        resolution: resolution ?? this.resolution,
        seconds: seconds ?? this.seconds,
        format: format ?? this.format,
        subtitles: subtitles ?? this.subtitles,
        audio: audio ?? this.audio,
        watermark: watermark ?? this.watermark,
        layout: layout ?? this.layout,
        lyricsTitle: lyricsTitle ?? this.lyricsTitle,
        lyricsRatio: lyricsRatio ?? this.lyricsRatio,
        byRows: byRows ?? this.byRows,
        rangeStart: rangeStart ?? this.rangeStart,
        rangeEnd: rangeEnd ?? this.rangeEnd,
        showAuthor: showAuthor ?? this.showAuthor,
      );

  /// Changes the model and drops choices that it does not support.
  VideoSetup withModel(VideoModel next) => copyWith(
        model: next,
        resolution: next.resolutions.contains(resolution) ? null : '720p',
        format: next.isNewest ? null : 'MP4',
        referenceVideo: next.isNewest ? null : '',
      );

  /// The cheaper choice offered when there are not enough coins (M10).
  VideoSetup get lowerCost =>
      withModel(VideoModel.seedance20Fast).copyWith(
        resolution: '720p',
        seconds: 5,
      );
}

/// SAMPLE prices. The real price must come from the server.
class VideoPricing {
  const VideoPricing._();

  static const lyricsVideo = 150;

  /// Coins for 10 seconds.
  static const _prices = {
    VideoModel.seedance25: {'480p': 400, '720p': 500},
    VideoModel.seedance20: {
      '480p': 450,
      '720p': 600,
      '1080p': 900,
      '4K': 1800,
    },
    VideoModel.seedance20Fast: {'480p': 300, '720p': 400},
    VideoModel.seedance20Mini: {'480p': 200, '720p': 300},
  };

  static int costOf(VideoSetup setup) {
    if (setup.isLyrics) return lyricsVideo;
    final base = _prices[setup.model]![setup.resolution]!;
    final part = switch (setup.seconds) { <= 5 => 0.625, <= 10 => 1, _ => 1.5 };
    // Up to the next 10 coins.
    return (base * part / 10).ceil() * 10;
  }
}

enum VideoStatus { processing, completed, failed }

/// How the list of videos is doing. The server connection must set it.
enum VideoLoad { ready, loading, offline }

enum CoinMove { hold, charge, refund }

/// One line of the generation history (M22).
class VideoCoinLine {
  const VideoCoinLine(this.job, this.move);
  final VideoJob job;
  final CoinMove move;

  bool get isRefund => move == CoinMove.refund;
  DateTime get time => isRefund ? job.when : job.started;

  /// Newest first. A failed request has a charge and a refund.
  static List<VideoCoinLine> of(List<VideoJob> jobs) => [
        for (final job in jobs) ...[
          if (job.status == VideoStatus.failed)
            VideoCoinLine(job, CoinMove.refund),
          VideoCoinLine(
            job,
            job.status == VideoStatus.processing
                ? CoinMove.hold
                : CoinMove.charge,
          ),
        ],
      ]..sort((a, b) => b.time.compareTo(a.time));
}

/// One request and, later, its video.
class VideoJob {
  const VideoJob({
    required this.id,
    required this.providerTask,
    required this.title,
    required this.setup,
    required this.cost,
    required this.status,
    required this.started,
    this.finished,
    this.stage = 2,
    this.errorCode = '',
    this.errorText = '',
    this.project,
    this.inLibrary = true,
    this.isSample = false,
    this.isDeleted = false,
  });

  /// "MV-48213".
  final String id;
  final String providerTask;
  final String title;
  final VideoSetup setup;
  final int cost;
  final VideoStatus status;
  final DateTime started;
  final DateTime? finished;

  /// 0 preparing, 1 submitted, 2 processing.
  final int stage;
  final String errorCode;
  final String errorText;

  /// Name of the project it is saved in.
  final String? project;

  /// False hides it from My Music Videos. It stays in the history.
  final bool inLibrary;

  /// Came with the demo, so its coins were never taken from this wallet.
  final bool isSample;

  /// The video is gone. Its coins stay in the history.
  final bool isDeleted;

  String get _number => id.replaceAll(RegExp(r'\D'), '');

  /// SAMPLE references until the wallet gives each payment its own.
  String get chargeReference => 'TX-$_number';
  String get refundReference => 'RF-$_number';

  DateTime get when => finished ?? started;
  String get ratio => setup.isLyrics ? setup.lyricsRatio : setup.ratio;
  String get resolution => setup.isLyrics ? '720p' : setup.resolution;
  String get format => setup.isLyrics ? 'MP4' : setup.format;
  String get modelName =>
      setup.isLyrics ? 'Lyrics Video' : setup.model.label;

  /// Length of the video in seconds.
  int get seconds => setup.isLyrics
      ? setup.byRows
          ? 30
          : setup.rangeEnd - setup.rangeStart
      : setup.seconds;

  /// "10 s", or "1:12" from one minute.
  String get lengthText => seconds < 60 ? '$seconds s' : videoClock(seconds);

  /// The last part of the share link.
  String get slug => title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');

  VideoJob copyWith({
    String? title,
    VideoStatus? status,
    DateTime? finished,
    int? stage,
    String? errorCode,
    String? errorText,
    String? project,
    bool? inLibrary,
    bool? isDeleted,
  }) =>
      VideoJob(
        id: id,
        providerTask: providerTask,
        title: title ?? this.title,
        setup: setup,
        cost: cost,
        status: status ?? this.status,
        started: started,
        finished: finished ?? this.finished,
        stage: stage ?? this.stage,
        errorCode: errorCode ?? this.errorCode,
        errorText: errorText ?? this.errorText,
        project: project ?? this.project,
        inLibrary: inLibrary ?? this.inLibrary,
        isSample: isSample,
        isDeleted: isDeleted ?? this.isDeleted,
      );
}
