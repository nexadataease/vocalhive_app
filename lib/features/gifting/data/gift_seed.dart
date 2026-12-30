// DEMO DATA — replace when backend endpoint is available.
// Gift gallery categories and prices in V-Coins (Gifting groups E-G).
import 'package:flutter/material.dart';

import '../domain/gift.dart';
import '../../vocalhive/data/home_seed.dart';

class GiftSeed {
  const GiftSeed._();

  static const categories = <String>[
    'All',
    'Fun',
    'Friendship',
    'Love',
    'Music',
    'Celebration',
    'Luxury',
  ];

  static const gifts = <VhGift>[
    VhGift(id: 'g1', name: 'Golden Mic', category: 'Music', coins: 500, icon: Icons.mic_external_on, gradientKey: 'gold', description: 'The classic creator gift. Shines on every profile.'),
    VhGift(id: 'g2', name: 'Starburst', category: 'Fun', coins: 200, icon: Icons.auto_awesome, gradientKey: 'orange', description: 'A burst of stars for a great moment.'),
    VhGift(id: 'g3', name: 'Rose', category: 'Love', coins: 50, icon: Icons.local_florist, gradientKey: 'orange', description: 'Say it with a rose.'),
    VhGift(id: 'g4', name: 'Fireworks', category: 'Celebration', coins: 1000, icon: Icons.celebration, gradientKey: 'blue', description: 'Light up the chat with fireworks.'),
    VhGift(id: 'g5', name: 'Crown', category: 'Luxury', coins: 2500, icon: Icons.workspace_premium, gradientKey: 'gold', description: 'Crown a creator at the top of the leaderboard.'),
    VhGift(id: 'g6', name: 'Drum Roll', category: 'Music', coins: 300, icon: Icons.music_note, gradientKey: 'navy', description: 'A drum roll before the big drop.'),
    VhGift(id: 'g7', name: 'Applause', category: 'Fun', coins: 120, icon: Icons.back_hand, gradientKey: 'green', description: 'Clap for a performance well done.'),
    VhGift(id: 'g8', name: 'Heart', category: 'Love', coins: 80, icon: Icons.favorite, gradientKey: 'orange', description: 'Send some love.'),
    VhGift(id: 'g9', name: 'Friendship Bracelet', category: 'Friendship', coins: 150, icon: Icons.handshake, gradientKey: 'green', description: 'For the friends who keep the vibes going.'),
    VhGift(id: 'g10', name: 'Party Pop', category: 'Celebration', coins: 400, icon: Icons.bolt, gradientKey: 'blue', description: 'Pop the confetti for a milestone.'),
    VhGift(id: 'g11', name: 'DJ Booth', category: 'Luxury', coins: 5000, icon: Icons.headphones, gradientKey: 'navy', description: 'The ultimate DJ gift.'),
    VhGift(id: 'g12', name: 'Ring of Lights', category: 'Friendship', coins: 800, icon: Icons.light_mode, gradientKey: 'gold', description: 'Show a friend they are seen.'),
  ];

  static const history = <GiftRecord>[
    GiftRecord(id: 'h1', giftName: 'Golden Mic', counterparty: 'Ada Vibes', coins: 500, time: 'Today, 9:02 AM', sent: false),
    GiftRecord(id: 'h2', giftName: 'Starburst', counterparty: 'DJ King Zino', coins: 200, time: 'Yesterday, 8:14 PM', sent: true),
    GiftRecord(id: 'h3', giftName: 'Rose', counterparty: 'Music Life', coins: 50, time: 'Yesterday, 1:30 PM', sent: true),
    GiftRecord(id: 'h4', giftName: 'Crown', counterparty: 'Vocalhive Official', coins: 2500, time: 'Dec 24, 3:10 PM', sent: false),
  ];

  static const leaderboard = <GiftRanking>[
    GiftRanking('DJ King Zino', 48200, 312, HomeSeed.djAvatar),
    GiftRanking('Ada Vibes', 36400, 245, HomeSeed.adaAvatar),
    GiftRanking('Music Life', 21150, 168, HomeSeed.musicLifeAvatar),
    GiftRanking('Vocalhive Official', 15800, 96, HomeSeed.userAvatar),
    GiftRanking('Chidi Beats', 9400, 61, null),
  ];

  static VhGift byId(String id) => gifts.firstWhere(
        (g) => g.id == id,
        orElse: () => gifts.first,
      );
}
