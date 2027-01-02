// Contest data used by the screens. Built from the backend, or from ContestSeed in demo mode.
import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/vh_contest.dart';

class ContestInfo {
  const ContestInfo({
    this.id = '',
    this.season = '',
    this.title = '',
    this.tagline = '',
    this.prizePool = '',
    this.stages = const [],
    this.prizes = const [],
    this.rules = const [],
    this.judges = const [],
    this.contestants = const [],
    this.registrationOpen = false,
    this.resultsPublished = false,
    this.registration,
  });

  final String id;
  final String season;
  final String title;
  final String tagline;
  final String prizePool;
  final List<StageInfo> stages;
  final List<(String, String)> prizes;
  final List<String> rules;
  final List<(String, String)> judges;
  final List<LeadershipEntry> contestants;
  final bool registrationOpen;

  /// Judges' scores are hidden until an admin publishes them.
  final bool resultsPublished;
  final ContestRegistration? registration;

  /// The running stage, else the next one, else the last one.
  int get currentStage {
    for (final status in const ['active', 'upcoming']) {
      for (final s in stages) {
        if (s.status == status) return s.number;
      }
    }
    return stages.isEmpty ? 1 : stages.last.number;
  }

  /// GET /api/v1/app/contests/current.
  factory ContestInfo.fromJson(Map<String, dynamic> json) {
    final currency = _text(json['currency'], 'NGN');
    final registration = json['myRegistration'];
    return ContestInfo(
      id: _text(json['id']),
      season: _text(json['season']),
      title: _text(json['title']),
      tagline: _text(json['description']),
      prizePool: _money(json['prizePoolMinor'], currency) ?? _text(json['prizeDescription']),
      stages: jsonList(json['stages']).map(_stage).toList(growable: false),
      prizes: [
        for (final p in jsonList(json['prizes']))
          (
            _text(p['title']),
            [_money(p['amountMinor'], currency), p['description']]
                .whereType<String>()
                .where((v) => v.isNotEmpty)
                .join(' + '),
          ),
      ],
      rules: json['rules'] is List
          ? (json['rules'] as List).map((r) => r.toString()).toList(growable: false)
          : const [],
      judges: [
        for (final j in jsonList(json['judges'])) (_text(j['name']), _text(j['category'], 'Judge')),
      ],
      contestants: [
        for (final c in jsonList(json['contestants']))
          LeadershipEntry(
            id: _text(c['id']),
            name: _text(c['name'], 'Contestant'),
            title: _text(c['genre']),
            score: double.tryParse(_text(c['score'])) ?? 0,
            votes: _int(c['votes']),
          ),
      ],
      registrationOpen: json['registrationOpen'] == true,
      resultsPublished: json['resultsPublished'] == true,
      registration:
          registration is Map ? ContestRegistration.fromJson(jsonObject(registration)) : null,
    );
  }

  static StageInfo _stage(Map<String, dynamic> json) {
    final number = _int(json['number']);
    final judges = _int(json['judgeWeight']);
    final public = _int(json['publicWeight']);
    return StageInfo(
      number: number,
      // Figma frames C04-C11 are stages 1-8.
      code: 'C${(number + 3).toString().padLeft(2, '0')}',
      title: _text(json['title']),
      dates: _dates(json['startsAt'], json['endsAt']),
      description: public == 0
          ? 'Judges decide this stage.'
          : 'Judges count for $judges% and audience votes for $public%.',
      status: _text(json['status'], 'upcoming'),
    );
  }

  static String _dates(Object? start, Object? end) {
    final days = {
      for (final value in [start, end])
        if (DateTime.tryParse(_text(value)) case final date?) VhFormat.date(date),
    };
    return days.isEmpty ? 'Dates to be announced' : days.join(' – ');
  }

  static String? _money(Object? minor, String currency) {
    final value = int.tryParse(_text(minor));
    if (value == null || value == 0) return null;
    return currency == 'NGN'
        ? VhFormat.naira(value / 100)
        : '$currency ${VhFormat.thousands(value / 100)}';
  }

  static String _text(Object? value, [String fallback = '']) {
    final text = value?.toString() ?? '';
    return text.isEmpty ? fallback : text;
  }

  static int _int(Object? value) => value is num ? value.toInt() : 0;
}

class ContestRegistration {
  const ContestRegistration({
    required this.displayName,
    required this.reference,
    required this.status,
  });

  final String displayName;
  final String reference;
  final String status;

  factory ContestRegistration.fromJson(Map<String, dynamic> json) => ContestRegistration(
        displayName: json['displayName']?.toString() ?? '',
        reference: json['entryReference']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
      );

  String get statusLabel => switch (status) {
        'submitted' || 'under_review' => 'Under review (C22)',
        'approved' => 'Approved',
        'qualified' => 'Qualified (C23)',
        'rejected' || 'disqualified' => 'Not qualified (C24)',
        _ => status,
      };
}
