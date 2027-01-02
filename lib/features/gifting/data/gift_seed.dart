// DEMO DATA — replace when the gift endpoints are available.
// Gift gallery categories and prices in V-Coins (Gifting groups E-G).
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../domain/gift.dart';
import '../../vocalhive/data/home_seed.dart';

/// Texts at the top and bottom of a category page.
class GiftCategoryInfo {
  const GiftCategoryInfo({
    required this.title,
    required this.short,
    required this.count,
    required this.pickTitle,
    required this.pickId,
    required this.note,
  });
  final String title;

  /// Shorter name for narrow places.
  final String short;

  /// Follows the number, for example "festive gifts".
  final String count;
  final String pickTitle;
  final String pickId;
  final String note;
}

class GiftSeed {
  const GiftSeed._();

  static const categories = <String>[
    'All',
    'VH Specials',
    'Signature Collection',
    'Music Vibes',
    'Luxury',
    'Celebration',
    'Fun',
    'Friendship',
  ];

  static const info = <String, GiftCategoryInfo>{
    'All': GiftCategoryInfo(
      title: 'All Gifts',
      short: 'All Gifts',
      count: 'gifts available',
      pickTitle: 'GIFT OF THE DAY',
      pickId: 'g1',
      note: 'Coins are only for virtual gifts. They cannot be cashed out.',
    ),
    'VH Specials': GiftCategoryInfo(
      title: 'VH Specials',
      short: 'VH Specials',
      count: 'exclusive gifts',
      pickTitle: 'VH SPECIAL OF THE DAY',
      pickId: 'vh6',
      note: 'VH Specials are limited virtual gifts. Coins are never cash.',
    ),
    'Signature Collection': GiftCategoryInfo(
      title: 'Signature Collection',
      short: 'Signature',
      count: 'signature gifts',
      pickTitle: 'SIGNATURE PICK OF THE DAY',
      pickId: 'si1',
      note: 'Signature Collection gifts are virtual. Coins are never cash.',
    ),
    'Music Vibes': GiftCategoryInfo(
      title: 'Music Vibes',
      short: 'Music Vibes',
      count: 'music gifts',
      pickTitle: 'MUSIC VIBE OF THE DAY',
      pickId: 'mu4',
      note: 'Music Vibes gifts are virtual. Coins are never cash.',
    ),
    'Luxury': GiftCategoryInfo(
      title: 'Luxury',
      short: 'Luxury',
      count: 'luxury gifts',
      pickTitle: 'LUXURY PICK OF THE DAY',
      pickId: 'lu6',
      note: 'Luxury gifts are virtual items. Coins are never cash.',
    ),
    'Celebration': GiftCategoryInfo(
      title: 'Celebration',
      short: 'Celebration',
      count: 'festive gifts',
      pickTitle: 'FESTIVE PICK OF THE DAY',
      pickId: 'ce9',
      note: 'Celebration gifts are virtual items. Coins are never cash.',
    ),
    'Fun': GiftCategoryInfo(
      title: 'Fun',
      short: 'Fun',
      count: 'fun gifts',
      pickTitle: 'FUN PICK OF THE DAY',
      pickId: 'fu5',
      note: 'Fun gifts are virtual items. Coins are never cash.',
    ),
    'Friendship': GiftCategoryInfo(
      title: 'Friendship',
      short: 'Friendship',
      count: 'friendship gifts',
      pickTitle: 'FRIEND PICK OF THE DAY',
      pickId: 'fr6',
      note: 'Friendship gifts are virtual items. Coins are never cash.',
    ),
  };

  /// The gifts on the All Gifts page, in order. Two come from other pages.
  static const _popular = [
    'g2', 'g3', 'g4', 'g1', 'g5', 'g6', 'mu1', 'g7', 'ce3', //
  ];

  static const gifts = <VhGift>[
    // Popular: on the All Gifts page only. Golden Crown is the default gift.
    VhGift(id: 'g1', name: 'Golden Crown', category: 'Popular', tag: 'TOP GIFT', coins: 2500, style: GiftStyle.gold, glyph: GiftGlyph.crown),
    VhGift(id: 'g2', name: 'Rose', category: 'Popular', tag: 'POPULAR', coins: 20, style: GiftStyle.rose, icon: Icons.local_florist),
    VhGift(id: 'g3', name: 'Heart', category: 'Popular', tag: 'POPULAR', coins: 50, style: GiftStyle.red, icon: Icons.favorite),
    VhGift(id: 'g4', name: 'Teddy Bear', category: 'Popular', tag: 'COZY', coins: 150, style: GiftStyle.amber, icon: Icons.emoji_emotions),
    VhGift(id: 'g5', name: 'Diamond Ring', category: 'Popular', tag: 'PREMIUM', coins: 3500, style: GiftStyle.sky, icon: Icons.diamond),
    VhGift(id: 'g6', name: 'Love Letter', category: 'Popular', tag: 'SWEET', coins: 100, style: GiftStyle.letter, icon: Icons.mail),
    VhGift(id: 'g7', name: 'Diamond', category: 'Popular', tag: 'PREMIUM', coins: 1800, style: GiftStyle.ice, icon: Icons.diamond),

    // VH Specials
    VhGift(id: 'vh1', name: 'VH Star', category: 'VH Specials', tag: 'VH SPECIAL', coins: 800, style: GiftStyle.blue, icon: Icons.star_rounded),
    VhGift(id: 'vh2', name: 'Vocalhive Crown', category: 'VH Specials', tag: 'VH SPECIAL', coins: 5000, style: GiftStyle.blue, glyph: GiftGlyph.crown),
    VhGift(id: 'vh3', name: 'VH Diamond', category: 'VH Specials', tag: 'VH SPECIAL', coins: 3000, style: GiftStyle.blue, icon: Icons.diamond),
    VhGift(id: 'vh4', name: 'Golden Microphone', category: 'VH Specials', tag: 'VH SPECIAL', coins: 2000, style: GiftStyle.blue, icon: Icons.mic),
    VhGift(id: 'vh5', name: 'VH Royal Throne', category: 'VH Specials', tag: 'VH SPECIAL', coins: 10000, style: GiftStyle.blue, icon: Icons.leaderboard),
    VhGift(id: 'vh6', name: 'Vocalhive Superstar', category: 'VH Specials', tag: 'VH SPECIAL', coins: 15000, style: GiftStyle.blue, icon: Icons.auto_awesome),
    VhGift(id: 'vh7', name: 'VH Golden Heart', category: 'VH Specials', tag: 'VH SPECIAL', coins: 1200, style: GiftStyle.blue, icon: Icons.favorite),
    VhGift(id: 'vh8', name: 'VH Vibe Trophy', category: 'VH Specials', tag: 'VH SPECIAL', coins: 4500, style: GiftStyle.blue, icon: Icons.emoji_events),
    VhGift(id: 'vh9', name: 'VH Platinum Mic', category: 'VH Specials', tag: 'VH SPECIAL', coins: 7500, style: GiftStyle.blue, icon: Icons.mic_external_on),

    // Signature Collection
    VhGift(id: 'si1', name: 'Signature Rose', category: 'Signature Collection', tag: 'SIGNATURE', coins: 1200, style: GiftStyle.violet, icon: Icons.local_florist),
    VhGift(id: 'si2', name: 'Royal Butterfly', category: 'Signature Collection', tag: 'SIGNATURE', coins: 1800, style: GiftStyle.violet, icon: Icons.filter_vintage),
    VhGift(id: 'si3', name: 'Crystal Swan', category: 'Signature Collection', tag: 'SIGNATURE', coins: 2200, style: GiftStyle.violet, icon: Icons.ac_unit),
    VhGift(id: 'si4', name: 'Golden Phoenix', category: 'Signature Collection', tag: 'SIGNATURE', coins: 4000, style: GiftStyle.violet, icon: Icons.local_fire_department),
    VhGift(id: 'si5', name: 'Diamond Heart', category: 'Signature Collection', tag: 'SIGNATURE', coins: 5500, style: GiftStyle.violet, icon: Icons.favorite),
    VhGift(id: 'si6', name: 'Royal Emblem', category: 'Signature Collection', tag: 'SIGNATURE', coins: 8000, style: GiftStyle.violet, icon: Icons.verified_user),
    VhGift(id: 'si7', name: 'Velvet Rose', category: 'Signature Collection', tag: 'SIGNATURE', coins: 1500, style: GiftStyle.violet, icon: Icons.local_florist),
    VhGift(id: 'si8', name: 'Golden Harp', category: 'Signature Collection', tag: 'SIGNATURE', coins: 3200, style: GiftStyle.violet, icon: CupertinoIcons.music_note_2),
    VhGift(id: 'si9', name: 'Crystal Crown', category: 'Signature Collection', tag: 'SIGNATURE', coins: 6500, style: GiftStyle.violet, glyph: GiftGlyph.crown),

    // Music Vibes
    VhGift(id: 'mu1', name: 'Microphone', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 200, style: GiftStyle.aqua, icon: Icons.mic),
    VhGift(id: 'mu2', name: 'Headphones', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 350, style: GiftStyle.aqua, icon: Icons.headphones),
    VhGift(id: 'mu3', name: 'Musical Notes', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 120, style: GiftStyle.aqua, icon: CupertinoIcons.music_note_2),
    VhGift(id: 'mu4', name: 'DJ Turntable', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 600, style: GiftStyle.aqua, icon: Icons.album),
    VhGift(id: 'mu5', name: 'Golden Record', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 1500, style: GiftStyle.aqua, icon: Icons.album),
    VhGift(id: 'mu6', name: 'Concert Stage', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 4500, style: GiftStyle.aqua, icon: Icons.sensors),
    VhGift(id: 'mu7', name: 'Vinyl Classic', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 900, style: GiftStyle.aqua, icon: Icons.album),
    VhGift(id: 'mu8', name: 'Bass Drop', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 450, style: GiftStyle.aqua, icon: Icons.volume_up),
    VhGift(id: 'mu9', name: 'Encore Stage', category: 'Music Vibes', tag: 'MUSIC VIBE', coins: 7000, style: GiftStyle.aqua, icon: Icons.star_rounded),

    // Luxury
    VhGift(id: 'lu1', name: 'Sports Car', category: 'Luxury', tag: 'LUXURY', coins: 12000, style: GiftStyle.gold, icon: Icons.directions_car),
    VhGift(id: 'lu2', name: 'Private Jet', category: 'Luxury', tag: 'LUXURY', coins: 20000, style: GiftStyle.gold, icon: Icons.flight),
    VhGift(id: 'lu3', name: 'Diamond Necklace', category: 'Luxury', tag: 'LUXURY', coins: 6000, style: GiftStyle.gold, icon: Icons.diamond),
    VhGift(id: 'lu4', name: 'Luxury Yacht', category: 'Luxury', tag: 'LUXURY', coins: 25000, style: GiftStyle.gold, icon: Icons.directions_boat),
    VhGift(id: 'lu5', name: 'Golden Mansion', category: 'Luxury', tag: 'LUXURY', coins: 50000, style: GiftStyle.gold, icon: Icons.home_rounded),
    VhGift(id: 'lu6', name: 'Royal Crown', category: 'Luxury', tag: 'LUXURY', coins: 30000, style: GiftStyle.gold, glyph: GiftGlyph.crown),
    VhGift(id: 'lu7', name: 'Gold Watch', category: 'Luxury', tag: 'LUXURY', coins: 8500, style: GiftStyle.gold, icon: Icons.watch),
    VhGift(id: 'lu8', name: 'Crystal Chandelier', category: 'Luxury', tag: 'LUXURY', coins: 15000, style: GiftStyle.gold, icon: Icons.lightbulb),
    VhGift(id: 'lu9', name: 'Platinum Ring', category: 'Luxury', tag: 'LUXURY', coins: 18000, style: GiftStyle.gold, icon: Icons.diamond),

    // Celebration
    VhGift(id: 'ce1', name: 'Birthday Cake', category: 'Celebration', tag: 'FESTIVE', coins: 300, style: GiftStyle.festive, icon: Icons.cake),
    VhGift(id: 'ce2', name: 'Champagne Celebration', category: 'Celebration', tag: 'FESTIVE', coins: 700, style: GiftStyle.festive, icon: Icons.wine_bar),
    VhGift(id: 'ce3', name: 'Fireworks', category: 'Celebration', tag: 'FESTIVE', coins: 1200, style: GiftStyle.festive, icon: Icons.auto_awesome),
    VhGift(id: 'ce4', name: 'Party Popper', category: 'Celebration', tag: 'FESTIVE', coins: 400, style: GiftStyle.festive, icon: Icons.celebration),
    VhGift(id: 'ce5', name: 'Confetti Blast', category: 'Celebration', tag: 'FESTIVE', coins: 800, style: GiftStyle.festive, icon: Icons.auto_awesome),
    VhGift(id: 'ce6', name: 'Celebration Balloon', category: 'Celebration', tag: 'FESTIVE', coins: 250, style: GiftStyle.festive, glyph: GiftGlyph.balloon),
    VhGift(id: 'ce7', name: 'Gift Box', category: 'Celebration', tag: 'FESTIVE', coins: 350, style: GiftStyle.festive, icon: CupertinoIcons.gift_fill),
    VhGift(id: 'ce8', name: 'Candle Wish', category: 'Celebration', tag: 'FESTIVE', coins: 180, style: GiftStyle.festive, icon: Icons.local_fire_department),
    VhGift(id: 'ce9', name: 'Grand Finale', category: 'Celebration', tag: 'FESTIVE', coins: 2500, style: GiftStyle.festive, icon: Icons.star_rounded),

    // Fun
    VhGift(id: 'fu1', name: 'Dancing Monkey', category: 'Fun', tag: 'FUN', coins: 150, style: GiftStyle.teal, icon: Icons.pets),
    VhGift(id: 'fu2', name: 'Funny Face', category: 'Fun', tag: 'FUN', coins: 80, style: GiftStyle.teal, icon: Icons.emoji_emotions),
    VhGift(id: 'fu3', name: 'Cartoon Rocket', category: 'Fun', tag: 'FUN', coins: 250, style: GiftStyle.teal, icon: Icons.rocket_launch),
    VhGift(id: 'fu4', name: 'Crazy Chicken', category: 'Fun', tag: 'FUN', coins: 180, style: GiftStyle.teal, icon: Icons.egg),
    VhGift(id: 'fu5', name: 'Dancing Alien', category: 'Fun', tag: 'FUN', coins: 350, style: GiftStyle.teal, glyph: GiftGlyph.planet),
    VhGift(id: 'fu6', name: 'Laughing Emoji', category: 'Fun', tag: 'FUN', coins: 60, style: GiftStyle.teal, icon: Icons.sentiment_very_satisfied),
    VhGift(id: 'fu7', name: 'Silly Banana', category: 'Fun', tag: 'FUN', coins: 90, style: GiftStyle.teal, icon: Icons.icecream),
    VhGift(id: 'fu8', name: 'Boogie Bot', category: 'Fun', tag: 'FUN', coins: 220, style: GiftStyle.teal, icon: Icons.smart_toy),
    VhGift(id: 'fu9', name: 'Party Duck', category: 'Fun', tag: 'FUN', coins: 130, style: GiftStyle.teal, glyph: GiftGlyph.balloon),

    // Friendship
    VhGift(id: 'fr1', name: 'Friendship Bracelet', category: 'Friendship', tag: 'FRIEND', coins: 120, style: GiftStyle.pink, icon: Icons.all_inclusive),
    VhGift(id: 'fr2', name: 'Bestie Heart', category: 'Friendship', tag: 'FRIEND', coins: 200, style: GiftStyle.pink, icon: Icons.favorite),
    VhGift(id: 'fr3', name: 'Double Hearts', category: 'Friendship', tag: 'FRIEND', coins: 300, style: GiftStyle.pink, glyph: GiftGlyph.hearts),
    VhGift(id: 'fr4', name: 'Hug Bear', category: 'Friendship', tag: 'FRIEND', coins: 250, style: GiftStyle.pink, icon: Icons.emoji_emotions),
    VhGift(id: 'fr5', name: 'Friendship Cup', category: 'Friendship', tag: 'FRIEND', coins: 150, style: GiftStyle.pink, icon: Icons.emoji_events),
    VhGift(id: 'fr6', name: 'Forever Friends', category: 'Friendship', tag: 'FRIEND', coins: 500, style: GiftStyle.pink, icon: Icons.people),
    VhGift(id: 'fr7', name: 'High Five', category: 'Friendship', tag: 'FRIEND', coins: 70, style: GiftStyle.pink, icon: Icons.back_hand),
    VhGift(id: 'fr8', name: 'Sunshine Pal', category: 'Friendship', tag: 'FRIEND', coins: 110, style: GiftStyle.pink, icon: Icons.wb_sunny),
    VhGift(id: 'fr9', name: 'Partner In Crime', category: 'Friendship', tag: 'FRIEND', coins: 400, style: GiftStyle.pink, icon: Icons.verified_user),
  ];

  static const people = <GiftPerson>[
    GiftPerson(
      'Ada Vibes',
      handle: '@adavibes',
      details: '48.7K followers',
      photo: HomeSeed.adaAvatar,
    ),
    GiftPerson(
      'DJ King Zino',
      handle: '@djkingzino',
      details: '2.4M followers',
      photo: HomeSeed.djAvatar,
    ),
    GiftPerson(
      'Music Life',
      handle: '@musiclife',
      details: 'Music creator',
      photo: HomeSeed.musicLifeAvatar,
    ),
    GiftPerson(
      'MC Flex',
      handle: '@mcflex',
      details: 'Entertainer',
      photo: 'assets/images/trending-4.jpg',
    ),
  ];

  /// SAMPLE coin history, newest first. It ends at the demo wallet's 8,750.
  static const history = <CoinEntry>[
    CoinEntry(title: 'Golden Crown ×2', details: 'To Ada Vibes · Today 10:42', change: -5000, kind: CoinKind.sent, balance: 8750),
    CoinEntry(title: 'Golden Crown ×1', details: 'To Ada Vibes · Today 09:15', change: -2500, kind: CoinKind.sent, balance: 13750),
    CoinEntry(title: 'Coin Purchase', details: 'Dec 19 · Added to wallet', change: 12500, kind: CoinKind.purchase, balance: 16250),
    CoinEntry(title: 'Vocalhive Crown ×1', details: 'To DJ Michael · Live DJ · Dec 19', change: -5000, kind: CoinKind.sent, balance: 3750),
    CoinEntry(title: 'Coin Purchase', details: 'Dec 18 · Added to wallet', change: 7500, kind: CoinKind.purchase, balance: 8750),
    CoinEntry(title: 'Signature Rose ×1', details: 'From Maya Chen · Dec 17', change: 1200, kind: CoinKind.received, balance: 1250),
  ];

  /// SAMPLE numbers for the creator's gift statistics (G27).
  static const giftsReceived = 1248;
  static const coinsEarned = 86400;

  /// Gift id and how many were received, highest first.
  static const popular = [('g1', 412), ('si1', 286), ('vh1', 198)];

  /// Gift id, how many, who sent it and when.
  static const recent = [
    ('g1', 2, 'Joshua Carter', 'Today 10:42', 'Hope this makes your day!'),
    ('si1', 1, 'Maya Chen', 'Today 09:02', ''),
  ];

  /// SAMPLE gift wall of a creator: gift id, name on the wall and how many.
  static const wall = [
    ('g1', 'Golden Crown', 12),
    ('vh1', 'VH Star', 8),
    ('vh7', 'Royal Heart', 5),
    ('vh4', 'Golden Mic', 3),
    ('si1', 'Signature Rose', 6),
    ('g5', 'Diamond Ring', 2),
    ('g4', 'Teddy Bear', 4),
    ('ce3', 'Fireworks', 1),
  ];

  /// Gifts of a live DJ room, in the order of the design (G20).
  static const _djSpecials = [
    'vh1', 'vh4', 'vh3', 'vh7', 'vh8', 'vh5', 'vh2', 'vh6', 'vh9', //
  ];

  static List<VhGift> forDj(String category) => category == 'VH Specials'
      ? [for (final id in _djSpecials) byId(id)]
      : inCategory(category);

  /// SAMPLE event (G25).
  static const event = GiftEvent(
    name: 'Acoustic Night Live',
    time: 'Fri 8:00 PM',
    host: 'Vocalhive Music Community',
    going: 412,
    entry: 'Free entry',
    goal: 20000,
    raised: 12400,
    daysLeft: 9,
    giftIds: ['g1', 'vh1', 'si1', 'mu1', 'ce3'],
  );

  /// People who sent the most gifts, highest first.
  static const leaderboard = <GiftRanking>[
    GiftRanking('Joshua Carter', 12500, 5, GiftStyle.blue),
    GiftRanking('Maya Chen', 8000, 4, GiftStyle.violet),
    GiftRanking('Liam Brooks', 5200, 4, GiftStyle.aqua),
    GiftRanking('Sofia Reyes', 3400, 3, GiftStyle.festive),
    GiftRanking('Noah Kim', 2900, 3, GiftStyle.teal),
    GiftRanking('Ava Patel', 2500, 1, GiftStyle.gold),
    GiftRanking('Ethan Cole', 1800, 2, GiftStyle.violet),
    GiftRanking('Mia Turner', 1200, 1, GiftStyle.pink),
    GiftRanking('Chidi Beats', 950, 4, GiftStyle.blue),
    GiftRanking('Zara Bello', 600, 2, GiftStyle.red),
  ];

  static VhGift byId(String id) => gifts.firstWhere(
        (g) => g.id == id,
        orElse: () => gifts.first,
      );

  /// The gifts on one category page.
  static List<VhGift> inCategory(String category) => category == 'All'
      ? [for (final id in _popular) byId(id)]
      : [for (final g in gifts) if (g.category == category) g];

  /// Looks through every gift.
  static List<VhGift> search(String text) {
    final words = text.trim().toLowerCase();
    return [
      for (final g in gifts)
        if ('${g.name} ${g.category} ${g.tag}'.toLowerCase().contains(words)) g,
    ];
  }

  static GiftPerson person(String? name) {
    if (name == null || name.trim().isEmpty) return people.first;
    return people.firstWhere(
      (p) => p.name.toLowerCase() == name.trim().toLowerCase(),
      orElse: () => GiftPerson(name.trim()),
    );
  }
}
