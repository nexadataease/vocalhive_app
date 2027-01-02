// Gifting models (Gifting groups E-G in Figma).
import 'package:flutter/material.dart';

/// Shapes that the icon fonts do not have. See GiftOrb.
enum GiftGlyph { icon, crown, balloon, planet, hearts }

/// Colours of a gift: its ball, the ring around it and its small label.
enum GiftStyle {
  gold(Color(0xFFFFD86B), Color(0xFFAD4A00), Color(0xFFFFF8E4),
      Color(0xFF3A2600), Color(0xFFB45309)),
  rose(Color(0xFFFF9EB5), Color(0xFFBE1857), Color(0xFFFFEEF1),
      Colors.white, Color(0xFFDB1F4F)),
  red(Color(0xFFFF7086), Color(0xFFD5175A), Color(0xFFFFE4E8),
      Colors.white, Color(0xFFDB1F4F)),
  amber(Color(0xFFFFBA6B), Color(0xFFAD4A00), Color(0xFFFFF2E4),
      Colors.white, Color(0xFF0F7C8F)),
  sky(Color(0xFFA8D8FF), Color(0xFF1C6BFF), Color(0xFFEFF8FF),
      Colors.white, Color(0xFF7C3AED)),
  ice(Color(0xFFC0E2FF), Color(0xFF3B82F6), Color(0xFFF1F9FF),
      Colors.white, Color(0xFF7C3AED)),
  letter(Color(0xFFFFB3C6), Color(0xFFDE1744), Color(0xFFFFF1F5),
      Colors.white, Color(0xFFDB2777)),
  blue(Color(0xFF5490FF), Color(0xFF0636CC), Color(0xFFDFEAFF),
      Color(0xFFFFD76B), Color(0xFF1558E8)),
  violet(Color(0xFF9F70FF), Color(0xFF471A8E), Color(0xFFEDE4FF),
      Color(0xFFFFD76B), Color(0xFF6D28D9)),
  aqua(Color(0xFF22D3EE), Color(0xFF1553E7), Color(0xFFD7F7FC),
      Colors.white, Color(0xFF0F7490)),
  festive(Color(0xFFFF8A3D), Color(0xFFD61A5F), Color(0xFFFFE9DF),
      Colors.white, Color(0xFFBE1857)),
  teal(Color(0xFF2DD4BF), Color(0xFF0E6E8E), Color(0xFFD9F7F3),
      Colors.white, Color(0xFF0F766E)),
  pink(Color(0xFFFF9EB5), Color(0xFFBE1857), Color(0xFFFFEEF1),
      Colors.white, Color(0xFFBE1857));

  const GiftStyle(this.light, this.dark, this.glow, this.onBall, this.label);
  final Color light;
  final Color dark;
  final Color glow;
  final Color onBall;
  final Color label;
}

class VhGift {
  const VhGift({
    required this.id,
    required this.name,
    required this.category,
    required this.tag,
    required this.coins,
    required this.style,
    this.icon = Icons.star_rounded,
    this.glyph = GiftGlyph.icon,
  });

  final String id;
  final String name;

  /// A name from GiftSeed.categories, or "Popular" for All Gifts only.
  final String category;

  /// Small capital label on the card, for example "TOP GIFT".
  final String tag;
  final int coins;
  final GiftStyle style;

  /// Used when [glyph] is GiftGlyph.icon.
  final IconData icon;
  final GiftGlyph glyph;
}

/// Someone who can receive a gift.
class GiftPerson {
  const GiftPerson(this.name, {this.handle = '', this.details = '', this.photo});
  final String name;
  final String handle;

  /// Short line under the name, for example "48.7K followers".
  final String details;
  final String? photo;

  /// "Ada Vibes" -> "AV".
  String get initials => name
      .split(' ')
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0].toUpperCase())
      .join();
}

/// A gift that was just sent, with the coins before and after.
class SentGift {
  const SentGift({
    required this.gift,
    required this.quantity,
    required this.to,
    required this.before,
    required this.note,
  });
  final VhGift gift;
  final int quantity;
  final GiftPerson to;
  final num before;
  final String note;

  int get cost => gift.coins * quantity;
  num get after => before - cost;
}

/// A gift sent since the app opened.
class GiftRecord {
  const GiftRecord({
    required this.id,
    required this.giftId,
    required this.giftName,
    required this.quantity,
    required this.counterparty,
    required this.coins,
    required this.time,
  });

  /// The id of the wallet transaction that paid for it.
  final String id;
  final String giftId;
  final String giftName;
  final int quantity;
  final String counterparty;

  /// Total for the whole quantity.
  final int coins;
  final String time;
}

/// A gift that someone sent to the member (G19).
class ReceivedGift {
  const ReceivedGift({
    required this.gift,
    required this.from,
    this.quantity = 1,
    this.note = '',
  });
  final VhGift gift;
  final GiftPerson from;
  final int quantity;
  final String note;
}

/// The groups of the coin history (G26). `other` covers coins used elsewhere,
/// for example in the music studio.
enum CoinKind { sent, received, purchase, other }

/// One line of the coin history.
class CoinEntry {
  const CoinEntry({
    required this.title,
    required this.details,
    required this.change,
    required this.kind,
    this.balance,
  });
  final String title;
  final String details;

  /// Coins added (above zero) or taken (below zero).
  final num change;
  final CoinKind kind;

  /// Coins left afterwards. Null when it is not known.
  final num? balance;
}

/// A community event that collects gifts (G25).
class GiftEvent {
  const GiftEvent({
    required this.name,
    required this.time,
    required this.host,
    required this.going,
    required this.entry,
    required this.goal,
    required this.raised,
    required this.daysLeft,
    required this.giftIds,
  });
  final String name;
  final String time;
  final String host;
  final int going;
  final String entry;
  final int goal;
  final int raised;
  final int daysLeft;

  /// Gifts to choose from. The first one is chosen at the start.
  final List<String> giftIds;
}

/// One line of the gift leaderboard.
class GiftRanking {
  const GiftRanking(this.name, this.coins, this.gifts, this.style);
  final String name;
  final int coins;
  final int gifts;

  /// Colours of the round picture.
  final GiftStyle style;
}
