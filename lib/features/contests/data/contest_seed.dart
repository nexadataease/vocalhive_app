// DEMO DATA — replace when backend endpoint is available.
// VR Music Contest C01-C81: eight stages, contestants, leaderboard, prizes, rules.
import '../../../core/widgets/vh_contest.dart';
import '../../vocalhive/data/home_seed.dart';
import '../domain/contest_models.dart';

class ContestSeed {
  const ContestSeed._();

  static const info = ContestInfo(
    season: season,
    title: title,
    tagline: tagline,
    prizePool: '₦8,000,000',
    stages: stages,
    prizes: prizes,
    rules: rules,
    judges: judges,
    contestants: contestants,
    registrationOpen: true,
    resultsPublished: true,
  );

  static const season = 'Season 3 · 2027';
  static const title = 'Vocalhive VR Music Contest';
  static const tagline = 'Eight stages. One stage in virtual reality. Your voice, unmuted.';

  static const stages = <StageInfo>[
    StageInfo(
      number: 1,
      code: 'C04',
      title: 'Registration & Preliminary Screening',
      dates: 'Jan 5 – Jan 25, 2027',
      description: 'Submit your profile, contact details and one audition recording. Judges screen every entry.',
      status: 'active',
    ),
    StageInfo(
      number: 2,
      code: 'C05',
      title: 'Vocal Control & Pitch Precision',
      dates: 'Feb 1 – Feb 10, 2027',
      description: 'Show control of pitch, breath and tone on a set vocal exercise.',
    ),
    StageInfo(
      number: 3,
      code: 'C06',
      title: 'Rhythm & Timing Challenge',
      dates: 'Feb 15 – Feb 24, 2027',
      description: 'Perform against a changing tempo and keep the groove locked.',
    ),
    StageInfo(
      number: 4,
      code: 'C07',
      title: 'The Musical Versatility Round',
      dates: 'Mar 1 – Mar 10, 2027',
      description: 'Sing across two genres to prove range and adaptability.',
    ),
    StageInfo(
      number: 5,
      code: 'C08',
      title: 'Creativity & Originality Round',
      dates: 'Mar 15 – Mar 24, 2027',
      description: 'Present an original song or a bold new arrangement.',
    ),
    StageInfo(
      number: 6,
      code: 'C09',
      title: 'The Semi-Final Round',
      dates: 'Apr 1 – Apr 10, 2027',
      description: 'The top 20 perform live in the VR arena for a place in the final.',
    ),
    StageInfo(
      number: 7,
      code: 'C10',
      title: "The Finalists' Showcase",
      dates: 'Apr 18 – Apr 22, 2027',
      description: 'Finalists present a full showpiece and gather audience votes.',
    ),
    StageInfo(
      number: 8,
      code: 'C11',
      title: 'The Grand Finale',
      dates: 'May 1, 2027',
      description: 'The last eight compete live for the crown and the prize pool.',
    ),
  ];

  static const prizes = <(String, String)>[
    ('Grand Prize', '₦5,000,000 + recording deal'),
    ('1st Runner-up', '₦2,000,000 + studio credit'),
    ('2nd Runner-up', '₦1,000,000 + festival slot'),
    ('Top 20', 'VR showcase and certificate'),
  ];

  static const rules = <String>[
    'Open to registered Vocalhive creators aged 16 and above.',
    'One entry per creator per season. Entries cannot be edited after submission.',
    'All performances must be your own voice. AI voices are not allowed in judged rounds.',
    'Judges score each criterion from 0 to 10. Audience votes count for 30% from Stage 6.',
    'Respect the community. Harassment or hate content removes you from the contest.',
    'Prizes are paid to a KYC-verified wallet within 14 days of the finale.',
  ];

  static const contestants = <LeadershipEntry>[
    LeadershipEntry(id: 'ct1', name: 'Ada Vibes', title: 'Lagos · Soul / Afro-fusion', score: 9.4, votes: 4210, avatarAsset: HomeSeed.adaAvatar),
    LeadershipEntry(id: 'ct2', name: 'DJ King Zino', title: 'Abuja · Afrobeat', score: 9.1, votes: 3890, avatarAsset: HomeSeed.djAvatar),
    LeadershipEntry(id: 'ct3', name: 'Chidi Beats', title: 'Enugu · Highlife', score: 8.8, votes: 3120),
    LeadershipEntry(id: 'ct4', name: 'Music Life', title: 'Port Harcourt · R&B', score: 8.5, votes: 2870, avatarAsset: HomeSeed.musicLifeAvatar),
    LeadershipEntry(id: 'ct5', name: 'Temi Sound', title: 'Ibadan · Gospel', score: 8.1, votes: 2410, avatarAsset: HomeSeed.userAvatar),
    LeadershipEntry(id: 'ct6', name: 'Nneka Voice', title: 'Owerri · Neo-soul', score: 7.9, votes: 1990),
    LeadershipEntry(id: 'ct7', name: 'Zainab Tunes', title: 'Kano · Pop', score: 7.4, votes: 1520),
    LeadershipEntry(id: 'ct8', name: 'Femi Strings', title: 'Akure · Acoustic', score: 6.8, votes: 980),
  ];

  static const judges = <(String, String)>[
    ('Dr. Amaka Obi', 'Head Judge · Vocal Coach'),
    ('Emeka Nwosu', 'Producer · Lagos'),
    ('Tola Adeyemi', 'Music Director · VR Stage'),
  ];

  static const notifications = <(String, String, String)>[
    ('Stage 1 is open', 'Submit your audition before Jan 25, 2027.', '2h ago'),
    ('Judges announced', 'Three judges will score all eight stages.', 'Yesterday'),
    ('Qualifier list', 'Top 200 entries move to Stage 2.', 'Dec 20'),
  ];
}
