// Vocalhive social domain models.
import 'package:flutter/material.dart';


class FeedPost {
  const FeedPost({
    required this.id,
    required this.authorName,
    required this.authorHandle,
    required this.timeAgo,
    required this.groupName,
    required this.text,
    required this.verified,
    required this.likes,
    required this.comments,
    required this.shares,
    this.avatarAsset,
    this.imageAsset,
    this.imageOverlay,
    this.photos = const [],
    this.isFollowing = false,
    this.isEvent = false,
    this.hashtags = const [],
  });

  final String id;
  final String authorName;
  final String authorHandle;
  final String timeAgo;
  final String groupName;
  final String text;
  final bool verified;
  final int likes;
  final int comments;
  final int shares;
  final String? avatarAsset;
  final String? imageAsset;
  final String? imageOverlay;

  /// Photos picked by the user (file paths).
  final List<String> photos;
  final bool isFollowing;
  final bool isEvent;
  final List<String> hashtags;

  String get meta => '$timeAgo • $groupName';
}

class StoryItem {
  const StoryItem({
    required this.id,
    required this.name,
    required this.label,
    this.avatarAsset,
    this.photo,
    this.isAdd = false,
    this.isLive = false,
    this.isOwn = false,
  });

  final String id;
  final String name;
  final String label;
  final String? avatarAsset;

  /// Photo picked by the user (file path).
  final String? photo;
  final bool isAdd;
  final bool isLive;
  final bool isOwn;
}

class FeaturedGroup {
  const FeaturedGroup({
    required this.id,
    required this.name,
    required this.membersLabel,
    required this.icon,
    required this.gradientKey,
  });

  final String id;
  final String name;
  final String membersLabel;
  final IconData icon;
  final String gradientKey;
}

class Reel {
  const Reel({
    required this.id,
    required this.title,
    required this.author,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.music,
    this.avatarAsset,
    this.imageAsset,
    this.hashtags = const [],
  });

  final String id;
  final String title;
  final String author;
  final int likes;
  final int comments;
  final int shares;
  final String music;
  final String? avatarAsset;
  final String? imageAsset;
  final List<String> hashtags;
}

class LiveStream {
  const LiveStream({
    required this.id,
    required this.title,
    required this.host,
    required this.viewers,
    this.avatarAsset,
    this.imageAsset,
    this.category = '',
    this.tag = 'Live',
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String host;
  final int viewers;
  final String? avatarAsset;
  final String? imageAsset;

  /// Filter on the Live page: DJs, Music or Creators.
  final String category;

  /// Short description, e.g. "Live Music".
  final String tag;
  final bool isFeatured;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.time,
    required this.isMe,
    this.isGift = false,
  });

  final String id;
  final String sender;
  final String text;
  final String time;
  final bool isMe;
  final bool isGift;
}

class Conversation {
  const Conversation({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unread,
    this.avatarAsset,
    this.online = false,
  });

  final String id;
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  final String? avatarAsset;
  final bool online;
}

class VhNotification {
  const VhNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.section,
    this.unread = false,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final String section;
  final bool unread;
}

// // Vocalhive social domain models.
// import 'package:flutter/material.dart';


// class FeedPost {
//   const FeedPost({
//     required this.id,
//     required this.authorName,
//     required this.authorHandle,
//     required this.timeAgo,
//     required this.groupName,
//     required this.text,
//     required this.verified,
//     required this.likes,
//     required this.comments,
//     required this.shares,
//     this.avatarAsset,
//     this.imageAsset,
//     this.imageOverlay,
//     this.isFollowing = false,
//     this.isEvent = false,
//     this.hashtags = const [],
//   });

//   final String id;
//   final String authorName;
//   final String authorHandle;
//   final String timeAgo;
//   final String groupName;
//   final String text;
//   final bool verified;
//   final int likes;
//   final int comments;
//   final int shares;
//   final String? avatarAsset;
//   final String? imageAsset;
//   final String? imageOverlay;
//   final bool isFollowing;
//   final bool isEvent;
//   final List<String> hashtags;

//   String get meta => '$timeAgo • $groupName';
// }

// class StoryItem {
//   const StoryItem({
//     required this.id,
//     required this.name,
//     required this.label,
//     this.avatarAsset,
//     this.isAdd = false,
//     this.isLive = false,
//     this.isOwn = false,
//   });

//   final String id;
//   final String name;
//   final String label;
//   final String? avatarAsset;
//   final bool isAdd;
//   final bool isLive;
//   final bool isOwn;
// }

// class FeaturedGroup {
//   const FeaturedGroup({
//     required this.id,
//     required this.name,
//     required this.membersLabel,
//     required this.icon,
//     required this.gradientKey,
//   });

//   final String id;
//   final String name;
//   final String membersLabel;
//   final IconData icon;
//   final String gradientKey;
// }

// class Reel {
//   const Reel({
//     required this.id,
//     required this.title,
//     required this.author,
//     required this.likes,
//     required this.comments,
//     required this.shares,
//     required this.music,
//     this.avatarAsset,
//     this.imageAsset,
//     this.hashtags = const [],
//   });

//   final String id;
//   final String title;
//   final String author;
//   final int likes;
//   final int comments;
//   final int shares;
//   final String music;
//   final String? avatarAsset;
//   final String? imageAsset;
//   final List<String> hashtags;
// }

// class LiveStream {
//   const LiveStream({
//     required this.id,
//     required this.title,
//     required this.host,
//     required this.viewers,
//     this.avatarAsset,
//     this.imageAsset,
//     this.category = '',
//     this.tag = 'Live',
//     this.isFeatured = false,
//   });

//   final String id;
//   final String title;
//   final String host;
//   final int viewers;
//   final String? avatarAsset;
//   final String? imageAsset;

//   /// Filter on the Live page: DJs, Music or Creators.
//   final String category;

//   /// Short description, e.g. "Live Music".
//   final String tag;
//   final bool isFeatured;
// }

// class ChatMessage {
//   const ChatMessage({
//     required this.id,
//     required this.sender,
//     required this.text,
//     required this.time,
//     required this.isMe,
//     this.isGift = false,
//   });

//   final String id;
//   final String sender;
//   final String text;
//   final String time;
//   final bool isMe;
//   final bool isGift;
// }

// class Conversation {
//   const Conversation({
//     required this.id,
//     required this.name,
//     required this.lastMessage,
//     required this.time,
//     required this.unread,
//     this.avatarAsset,
//     this.online = false,
//   });

//   final String id;
//   final String name;
//   final String lastMessage;
//   final String time;
//   final int unread;
//   final String? avatarAsset;
//   final bool online;
// }

// class VhNotification {
//   const VhNotification({
//     required this.id,
//     required this.title,
//     required this.body,
//     required this.time,
//     required this.icon,
//     required this.section,
//     this.unread = false,
//   });

//   final String id;
//   final String title;
//   final String body;
//   final String time;
//   final IconData icon;
//   final String section;
//   final bool unread;
// }
