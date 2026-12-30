// DEMO DATA — replace when backend endpoint is available.
// Content for 05 · Community Home (frame 2:243) and the social screens.
import 'package:flutter/material.dart';

import '../domain/models.dart';

class HomeSeed {
  const HomeSeed._();

  static const String userAvatar = 'assets/images/avatar-user.jpg';
  static const String djAvatar = 'assets/images/avatar-dj.jpg';
  static const String adaAvatar = 'assets/images/avatar-ada.jpg';
  static const String musicLifeAvatar = 'assets/images/avatar-musiclife.jpg';
  static const String djHero = 'assets/images/post-dj.jpg';
  static const String welcomeSinger = 'assets/images/welcome-singer.jpg';

  static const stories = <StoryItem>[
    StoryItem(id: 'add', name: 'Add Story', label: 'Add Story', isAdd: true),
    StoryItem(
      id: 'live',
      name: 'Live Now',
      label: 'Live Now',
      avatarAsset: djAvatar,
      isLive: true,
    ),
    StoryItem(
      id: 'mine',
      name: 'My Story',
      label: 'My Story',
      avatarAsset: userAvatar,
      isOwn: true,
    ),
    StoryItem(
      id: 'vibes',
      name: 'Vibes',
      label: 'Vibes',
      avatarAsset: adaAvatar,
    ),
    StoryItem(
      id: 'music-life',
      name: 'Music Life',
      label: 'Music Life',
      avatarAsset: musicLifeAvatar,
    ),
  ];

  static const groups = <FeaturedGroup>[
    FeaturedGroup(
      id: 'music-creators',
      name: 'Music Creators',
      membersLabel: '286K Members',
      icon: Icons.music_note_rounded,
      gradientKey: 'navy',
    ),
    FeaturedGroup(
      id: 'djs-connect',
      name: 'DJs Connect',
      membersLabel: '124K Members',
      icon: Icons.headphones_rounded,
      gradientKey: 'orange',
    ),
    FeaturedGroup(
      id: 'music-video',
      name: 'Music Video',
      membersLabel: '482K Members',
      icon: Icons.groups_rounded,
      gradientKey: 'blue',
    ),
    FeaturedGroup(
      id: 'vr-contestants',
      name: 'VR Contest',
      membersLabel: '198K Members',
      icon: Icons.emoji_events_rounded,
      gradientKey: 'green',
    ),
  ];

  static const filters = <String>['Trending', 'Latest', 'Following', 'Events'];

  static const posts = <FeedPost>[
    FeedPost(
      id: 'p1',
      authorName: 'DJ King Zino',
      authorHandle: '@djkingzino',
      timeAgo: '2h ago',
      groupName: 'Music Creators',
      text:
          "The energy on Vocalhive is unmatched! 🔥 Let's keep the vibes going. #VocalhiveFamily",
      verified: true,
      likes: 3200,
      comments: 542,
      shares: 280,
      avatarAsset: djAvatar,
      imageAsset: djHero,
      imageOverlay: 'Vocalhive\nCommunity',
      hashtags: ['#VocalhiveFamily'],
    ),
    FeedPost(
      id: 'p2',
      authorName: 'Ada Vibes',
      authorHandle: '@adavibes',
      timeAgo: '4h ago',
      groupName: 'Music Lovers',
      text: 'Grateful to be part of this amazing community. Together we rise! 🙏 💙',
      verified: true,
      likes: 1250,
      comments: 98,
      shares: 41,
      avatarAsset: adaAvatar,
      isFollowing: true,
      isEvent: true,
      hashtags: ['#TogetherWeRise'],
    ),
  ];

  static const reels = <Reel>[
    Reel(
      id: 'r1',
      title: 'Afrobeat freestyle session',
      author: 'DJ King Zino',
      likes: 12400,
      comments: 318,
      shares: 96,
      music: 'Vocalhive Originals · Night Drive',
      avatarAsset: djAvatar,
      imageAsset: djHero,
    ),
    Reel(
      id: 'r2',
      title: 'Studio harmony take 3',
      author: 'Ada Vibes',
      likes: 8300,
      comments: 142,
      shares: 55,
      music: 'Ada Vibes · Rise Up',
      avatarAsset: adaAvatar,
      imageAsset: welcomeSinger,
    ),
    Reel(
      id: 'r3',
      title: 'Backstage before the live show',
      author: 'Music Life',
      likes: 5100,
      comments: 87,
      shares: 33,
      music: 'Music Life · Backstage',
      avatarAsset: musicLifeAvatar,
    ),
  ];

   static const liveStreams = <LiveStream>[
    LiveStream(
      id: 'l0',
      title: 'MIXHIVE Live DJ Session',
      host: 'DJ King Zino',
      viewers: 12500,
      avatarAsset: 'assets/images/trending-2.jpg',
      imageAsset: 'assets/images/discover-live.jpg',
      category: 'DJs',
      tag: 'DJ Performance',
      isFeatured: true,
    ),
    LiveStream(
      id: 'l1',
      title: 'Friday Night Vibes',
      host: 'DJ Bella',
      viewers: 8400,
      avatarAsset: 'assets/images/trending-1.jpg',
      imageAsset: 'assets/images/live-1.jpg',
      category: 'Music',
      tag: 'Music',
    ),
    LiveStream(
      id: 'l2',
      title: 'Acoustic Session',
      host: 'Ada Vibes',
      viewers: 4200,
      avatarAsset: 'assets/images/trending-3.jpg',
      imageAsset: 'assets/images/live-2.jpg',
      category: 'Music',
      tag: 'Live Music',
    ),
    LiveStream(
      id: 'l3',
      title: 'Naija Entertainment',
      host: 'MC Flex',
      viewers: 3800,
      avatarAsset: 'assets/images/trending-4.jpg',
      imageAsset: 'assets/images/live-3.jpg',
      category: 'Creators',
      tag: 'Entertainment',
    ),
    LiveStream(
      id: 'l4',
      title: 'Club Mix Experience',
      host: 'King Zino',
      viewers: 6100,
      avatarAsset: 'assets/images/trending-2.jpg',
      imageAsset: 'assets/images/live-4.jpg',
      category: 'DJs',
      tag: 'DJ Session',
    ),
  ];

  static const conversations = <Conversation>[
    Conversation(
      id: 'c1',
      name: 'DJ King Zino',
      lastMessage: 'Sent you a gift 🎤',
      time: '2m',
      unread: 2,
      avatarAsset: djAvatar,
      online: true,
    ),
    Conversation(
      id: 'c2',
      name: 'Ada Vibes',
      lastMessage: 'Are you joining the contest?',
      time: '18m',
      unread: 1,
      avatarAsset: adaAvatar,
    ),
    Conversation(
      id: 'c3',
      name: 'Music Life',
      lastMessage: 'New beat is ready for review.',
      time: '1h',
      unread: 0,
      avatarAsset: musicLifeAvatar,
    ),
  ];

  static const chatSeed = <ChatMessage>[
    ChatMessage(
      id: 'm1',
      sender: 'DJ King Zino',
      text: 'Hey! Are you watching the live show tonight?',
      time: '7:40 PM',
      isMe: false,
    ),
    ChatMessage(
      id: 'm2',
      sender: 'You',
      text: 'Yes, I will be there!',
      time: '7:42 PM',
      isMe: true,
    ),
    ChatMessage(
      id: 'm3',
      sender: 'DJ King Zino',
      text: '🎁 DJ King Zino sent you a gift',
      time: '7:43 PM',
      isMe: false,
      isGift: true,
    ),
  ];

  static const notifications = <VhNotification>[
    VhNotification(
      id: 'n1',
      title: 'DJ King Zino liked your post',
      body: 'Your post in Music Creators reached 3.2K likes.',
      time: '2m ago',
      icon: Icons.favorite_rounded,
      section: 'Today',
      unread: true,
    ),
    VhNotification(
      id: 'n2',
      title: 'Ada Vibes started following you',
      body: 'Say hi and share your music.',
      time: '25m ago',
      icon: Icons.person_add_alt_1_rounded,
      section: 'Today',
      unread: true,
    ),
    VhNotification(
      id: 'n3',
      title: 'VR Contest registration is open',
      body: 'Stage 1 closes in 3 days.',
      time: '1h ago',
      icon: Icons.emoji_events_rounded,
      section: 'Today',
      unread: true,
    ),
    VhNotification(
      id: 'n4',
      title: 'You received a gift',
      body: 'Vibes sent you a Golden Mic.',
      time: 'Yesterday',
      icon: Icons.card_giftcard_rounded,
      section: 'Earlier',
    ),
  ];

  static const following = <(String, String, int)>[
    ('DJ King Zino', djAvatar, 128400),
    ('Ada Vibes', adaAvatar, 42100),
    ('Music Life', musicLifeAvatar, 89300),
    ('Vocalhive Official', userAvatar, 212000),
  ];

  static const media = <(String, String, int)>[
    (djHero, 'Night Drive Session', 3200),
    (welcomeSinger, 'Studio Harmony', 1800),
    (djAvatar, 'Backstage', 940),
    (adaAvatar, 'Acoustic Sunday', 1250),
  ];
}
