import '../../domain/entities/community_models.dart';
import '../../domain/repositories/community_repository.dart';

/// Sample content for the community frames.
///
/// The backend endpoints for feeds, stories and messages are not defined yet.
/// Replace these getters with API calls (through `ApiClient`) when they exist.
class CommunityRepositoryImpl implements CommunityRepository {
  const CommunityRepositoryImpl();

  static const String storyAsset = 'assets/community_story.png';
  static const String heroAsset = 'assets/Hero.png';

  @override
  CommunityCreator get featuredCreator => const CommunityCreator(
        id: 'ada',
        name: 'Ada Vibes',
        handle: '@adavibes',
        role: 'Singer | Music Creator | Entertainer',
        initials: 'AV',
        verified: true,
        postsCount: '256',
        followersCount: '48.7K',
        followingCount: '412',
        bio: 'Creating sounds, sharing vibes and connecting through music. 💙',
        location: 'Lagos, Nigeria',
      );

  @override
  List<CommunityCreator> get trendingCreators => const [
        CommunityCreator(
          id: 'good_vibes',
          name: 'Good Vibes',
          handle: '@goodvibes',
          role: 'by DJ Bella',
          initials: 'GV',
          verified: true,
          views: '245K',
          backgroundValue: 0xFF6C4CF1,
        ),
        CommunityCreator(
          id: 'dream_big',
          name: 'Dream Big',
          handle: '@dreambig',
          role: 'by King Zino',
          initials: 'DB',
          verified: true,
          views: '189K',
          backgroundValue: 0xFF1558E8,
        ),
        CommunityCreator(
          id: 'feel_alright',
          name: 'Feel Alright',
          handle: '@feelalright',
          role: 'by Ada Vibes',
          initials: 'FA',
          verified: true,
          views: '176K',
          backgroundValue: 0xFFF0293A,
        ),
        CommunityCreator(
          id: 'naija_groove',
          name: 'Naija Groove',
          handle: '@naijagroove',
          role: 'by MC Flex',
          initials: 'NG',
          verified: true,
          views: '132K',
          backgroundValue: 0xFF0B1F4B,
        ),
      ];

  @override
  List<CommunityCreator> get followingCreators => const [
        CommunityCreator(
          id: 'king_zino',
          name: 'DJ King Zino',
          handle: '@djkingzino',
          role: 'DJ & Music Producer',
          initials: 'KZ',
          verified: true,
          online: true,
          mutualFollowers: 12,
          followLabel: FollowButtonStyle.softFollow,
        ),
        CommunityCreator(
          id: 'ada',
          name: 'Ada Vibes',
          handle: '@adavibes',
          role: 'Singer & Music Creator',
          initials: 'AV',
          verified: true,
          online: true,
          mutualFollowers: 8,
          followLabel: FollowButtonStyle.softFollow,
        ),
        CommunityCreator(
          id: 'dj_bella',
          name: 'DJ Bella',
          handle: '@djbella',
          role: 'DJ & Entertainer',
          initials: 'DB',
          mutualFollowers: 5,
          followLabel: FollowButtonStyle.softFollow,
        ),
        CommunityCreator(
          id: 'mc_flex',
          name: 'MC Flex',
          handle: '@mcflex',
          role: 'Music & Entertainment',
          initials: 'MF',
          mutualFollowers: 3,
          followLabel: FollowButtonStyle.softUnfollow,
        ),
        CommunityCreator(
          id: 'chris_beats',
          name: 'Chris Beats',
          handle: '@chrisbeats',
          role: 'Music Producer',
          initials: 'CB',
          mutualFollowers: 2,
          isFollowing: false,
          followLabel: FollowButtonStyle.filledFollow,
        ),
      ];

  @override
  CommunityStory get featuredStory => const CommunityStory(
        creatorId: 'king_zino',
        creatorName: 'DJ King Zino',
        creatorInitials: 'KZ',
        timeAgo: '2 hours ago',
        imageAsset: storyAsset,
        songTitle: 'Neon Nights',
        songArtist: 'DJ King Zino',
        views: '3.2K',
        likes: '542',
        comments: '280',
      );

  @override
  List<CommunityConversation> get conversations => const [
        CommunityConversation(
          id: 'king_zino',
          name: 'DJ King Zino',
          initials: 'KZ',
          preview: 'That mix was amazing! 🔥',
          time: '2m',
          verified: true,
          online: true,
          unread: 2,
        ),
        CommunityConversation(
          id: 'ada',
          name: 'Ada Vibes',
          initials: 'AV',
          preview: 'Thank you for the support 💙',
          time: '15m',
          verified: true,
          online: true,
          unreadPreview: true,
        ),
        CommunityConversation(
          id: 'dj_bella',
          name: 'DJ Bella',
          initials: 'DB',
          preview: 'Are you joining the live session tonight? 🔔',
          time: '1h',
          muted: true,
        ),
        CommunityConversation(
          id: 'mc_flex',
          name: 'MC Flex',
          initials: 'MF',
          preview: 'Check out this new track.',
          time: '3h',
        ),
        CommunityConversation(
          id: 'creators',
          name: 'Vocalhive Creators',
          initials: 'VC',
          preview: 'Ada Vibes: New collaboration dropping Friday 🎶',
          time: '25m',
          isGroup: true,
          unread: 3,
        ),
        CommunityConversation(
          id: 'naija',
          name: 'Naija Music Lovers',
          initials: 'NM',
          preview: 'MC Flex: Live session starts in 10 minutes!',
          time: '2h',
          isGroup: true,
          unread: 6,
        ),
      ];
}
