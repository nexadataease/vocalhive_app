// DEMO DATA — replace when backend endpoint is available.
// Judges' module J01-J99: assignments, criteria, history, resources.
import '../../../core/widgets/vh_contest.dart';
import '../../vocalhive/data/home_seed.dart';

class JudgeAssignment {
  const JudgeAssignment({
    required this.id,
    required this.code,
    required this.contestant,
    required this.stage,
    required this.performance,
    required this.deadline,
    required this.status,
    this.avatarAsset,
  });

  final String id;
  final String code;
  final String contestant;
  final String stage;
  final String performance;
  final String deadline;

  /// pending | submitted.
  final String status;
  final String? avatarAsset;
}

class JudgeSeed {
  const JudgeSeed._();

  static const criteria = <ScorecardCriterion>[
    ScorecardCriterion('vocal', 'Vocal Ability'),
    ScorecardCriterion('performance', 'Performance & Presence'),
    ScorecardCriterion('creativity', 'Creativity'),
    ScorecardCriterion('originality', 'Originality'),
    ScorecardCriterion('technique', 'Technique & Timing'),
  ];

  static const assignments = <JudgeAssignment>[
    JudgeAssignment(
      id: 'a1',
      code: 'C50',
      contestant: 'Ada Vibes',
      stage: 'Stage 6 · Semi-Final',
      performance: '“Rise Up” · Soul / Afro-fusion',
      deadline: 'Due in 2 days',
      status: 'pending',
      avatarAsset: HomeSeed.adaAvatar,
    ),
    JudgeAssignment(
      id: 'a2',
      code: 'C50',
      contestant: 'DJ King Zino',
      stage: 'Stage 6 · Semi-Final',
      performance: '“Night Drive” · Afrobeat',
      deadline: 'Due in 2 days',
      status: 'pending',
      avatarAsset: HomeSeed.djAvatar,
    ),
    JudgeAssignment(
      id: 'a3',
      code: 'C50',
      contestant: 'Chidi Beats',
      stage: 'Stage 5 · Creativity',
      performance: 'Original composition · Highlife',
      deadline: 'Submitted',
      status: 'submitted',
    ),
    JudgeAssignment(
      id: 'a4',
      code: 'C50',
      contestant: 'Music Life',
      stage: 'Stage 6 · Semi-Final',
      performance: '“Hold On” · R&B',
      deadline: 'Overdue by 1 day',
      status: 'pending',
      avatarAsset: HomeSeed.musicLifeAvatar,
    ),
  ];

  static const history = <(String, String, String)>[
    ('Chidi Beats', 'Stage 5 · Creativity', '8.6'),
    ('Temi Sound', 'Stage 5 · Creativity', '7.9'),
    ('Nneka Voice', 'Stage 5 · Creativity', '8.2'),
    ('Zainab Tunes', 'Stage 4 · Versatility', '7.4'),
  ];

  static const resources = <(String, String)>[
    ('Judging guidelines', 'J63 · Rules, conflict of interest and scoring guidance'),
    ('Inbox', 'J57-J59 · Judge messages and panel notes'),
    ('Compensation', 'J68 · Honorarium and payment status'),
    ('Certificate', 'J70 · Judge service certificate'),
  ];
}
