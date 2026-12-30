// DEMO DATA — replace when backend endpoint is available.
// Mixhive S01-S102: DJs, courses, equipment, mixes, bookings, battles, admin preview.
import '../../vocalhive/data/home_seed.dart';

class DjProfile {
  const DjProfile({
    required this.id,
    required this.name,
    required this.city,
    required this.genres,
    required this.rating,
    required this.startingPrice,
    required this.sessions,
    required this.available,
    this.avatarAsset,
  });

  final String id;
  final String name;
  final String city;
  final String genres;
  final double rating;
  final int startingPrice;
  final int sessions;
  final bool available;
  final String? avatarAsset;
}

class MixCourse {
  const MixCourse({
    required this.id,
    required this.title,
    required this.level,
    required this.lessons,
    required this.minutes,
    required this.enrolled,
  });

  final String id;
  final String title;
  final String level;
  final int lessons;
  final int minutes;
  final bool enrolled;
}

class MixProduct {
  const MixProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.seller,
    required this.rating,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final String seller;
  final double rating;
}

class MixTrack {
  const MixTrack(this.id, this.title, this.dj, this.duration, this.plays);
  final String id;
  final String title;
  final String dj;
  final String duration;
  final int plays;
}

class MixBattle {
  const MixBattle(this.id, this.title, this.opponent, this.status, this.votesFor, this.votesAgainst);
  final String id;
  final String title;
  final String opponent;
  final String status;
  final int votesFor;
  final int votesAgainst;
}

class MixhiveSeed {
  const MixhiveSeed._();

  static const quickActions = <(String, String, int, String)>[
    ('Hire a DJ', 'Virtual · Physical · Hybrid', 0, 'blue'),
    ('Go Live', 'Start a DJ show', 1, 'orange'),
    ('Events', 'Stage and rehearsals', 2, 'navy'),
    ('Battles', 'Contests and battles', 3, 'green'),
    ('Academy', 'Learn from top DJs', 4, 'blue'),
    ('Marketplace', 'Buy and sell gear', 5, 'orange'),
  ];

  static const djs = <DjProfile>[
    DjProfile(id: 'dj1', name: 'DJ King Zino', city: 'Abuja', genres: 'Afrobeat · Amapiano', rating: 4.9, startingPrice: 150000, sessions: 312, available: true, avatarAsset: HomeSeed.djAvatar),
    DjProfile(id: 'dj2', name: 'DJ Nova', city: 'Lagos', genres: 'House · Techno', rating: 4.7, startingPrice: 120000, sessions: 208, available: true),
    DjProfile(id: 'dj3', name: 'DJ Ada', city: 'Port Harcourt', genres: 'R&B · Soul', rating: 4.8, startingPrice: 140000, sessions: 176, available: false, avatarAsset: HomeSeed.adaAvatar),
    DjProfile(id: 'dj4', name: 'DJ Music Life', city: 'Ibadan', genres: 'Highlife · Afro-fusion', rating: 4.6, startingPrice: 95000, sessions: 141, available: true, avatarAsset: HomeSeed.musicLifeAvatar),
  ];

  static const courses = <MixCourse>[
    MixCourse(id: 'c1', title: 'DJ Foundations: Beat Matching', level: 'Beginner', lessons: 8, minutes: 95, enrolled: true),
    MixCourse(id: 'c2', title: 'Live Performance & Crowd Reading', level: 'Intermediate', lessons: 6, minutes: 78, enrolled: false),
    MixCourse(id: 'c3', title: 'Mixing & Mastering Your Set', level: 'Advanced', lessons: 10, minutes: 130, enrolled: false),
  ];

  static const quizQuestions = <(String, List<String>, int)>[
    ('What is the first step of beat matching?', ['Sync the BPM', 'Raise the gain', 'Apply reverb', 'Scratch the platter'], 0),
    ('Which control sets the track speed?', ['Crossfader', 'Pitch fader', 'EQ knob', 'Cue button'], 1),
    ('What does a crossfader do?', ['Boosts bass', 'Fades between two channels', 'Records the set', 'Starts the stream'], 1),
  ];

  static const products = <MixProduct>[
    MixProduct(id: 'pr1', name: 'Pioneer DDJ-FLX6 Controller', category: 'Controllers', price: 480000, seller: 'SoundHub Lagos', rating: 4.8),
    MixProduct(id: 'pr2', name: 'Shure SM58 Microphone', category: 'Microphones', price: 85000, seller: 'StagePro', rating: 4.9),
    MixProduct(id: 'pr3', name: 'Pioneer HDJ-X5 Headphones', category: 'Headphones', price: 125000, seller: 'SoundHub Lagos', rating: 4.7),
    MixProduct(id: 'pr4', name: 'LED Uplights (pair)', category: 'Lighting', price: 60000, seller: 'EventGear NG', rating: 4.5),
    MixProduct(id: 'pr5', name: 'JBL PartyBox 310 Speaker', category: 'Speakers', price: 620000, seller: 'StagePro', rating: 4.8),
  ];

  static const mixes = <MixTrack>[
    MixTrack('mx1', 'Friday Night Afrobeat Mix', 'DJ King Zino', '58:20', 12800),
    MixTrack('mx2', 'Sunset House Session', 'DJ Nova', '42:10', 8400),
    MixTrack('mx3', 'Sunday Soul Sessions', 'DJ Ada', '36:45', 5100),
  ];

  static const battles = <MixBattle>[
    MixBattle('b1', 'Afrobeat Clash: Zino vs Nova', 'DJ Nova', 'Live', 1240, 1180),
    MixBattle('b2', 'Battle for the Booth', 'DJ Music Life', 'Upcoming', 0, 0),
  ];

  static const eventTypes = <String>['Wedding', 'Club night', 'Birthday', 'Corporate', 'Festival'];
  static const performanceTypes = <String>['Virtual', 'Physical', 'Hybrid'];
  static const eventCategories = <String>['Wedding', 'Club', 'Corporate', 'Birthday', 'Festival', 'Private party'];

  static const adminTabs = <String>[
    'Overview',
    'Users & DJs',
    'Verification',
    'Bookings & disputes',
    'Payouts',
    'Live & content',
    'Catalog & pricing',
    'Battles',
    'Contests',
    'Academy',
    'Marketplace',
    'Business',
    'Notifications',
    'Analytics & audit',
  ];

  static DjProfile djById(String id) => djs.firstWhere((d) => d.id == id, orElse: () => djs.first);
  static MixProduct productById(String id) => products.firstWhere((p) => p.id == id, orElse: () => products.first);
}
