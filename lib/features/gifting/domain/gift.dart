// Gifting domain models (Gifting groups E-G, frames 70:11071, 78:12402-12450, 88:13303-13310).
import 'package:flutter/material.dart';


class VhGift {
  const VhGift({
    required this.id,
    required this.name,
    required this.category,
    required this.coins,
    required this.icon,
    required this.gradientKey,
    required this.description,
  });

  final String id;
  final String name;
  final String category;
  final int coins;
  final IconData icon;
  final String gradientKey;
  final String description;
}

class GiftRecord {
  const GiftRecord({
    required this.id,
    required this.giftName,
    required this.counterparty,
    required this.coins,
    required this.time,
    required this.sent,
  });

  final String id;
  final String giftName;
  final String counterparty;
  final int coins;
  final String time;
  final bool sent;
}

class GiftRanking {
  const GiftRanking(this.name, this.coins, this.gifts, this.avatarAsset);
  final String name;
  final int coins;
  final int gifts;
  final String? avatarAsset;
}
