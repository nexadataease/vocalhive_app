import 'package:equatable/equatable.dart';

/// A creator or music lover shown in the community screens.
class CommunityCreator extends Equatable {
  const CommunityCreator({
    required this.id,
    required this.name,
    required this.handle,
    required this.role,
    this.initials = '',
    this.imageAsset,
    this.imageUrl,
    this.backgroundValue,
    this.verified = false,
    this.online = false,
    this.isFollowing = true,
    this.followLabel = FollowButtonStyle.softFollow,
    this.mutualFollowers,
    this.views,
    this.followersCount = '0',
    this.followingCount = '0',
    this.postsCount = '0',
    this.bio = '',
    this.location = '',
  });

  final String id;
  final String name;
  final String handle;
  final String role;
  final String initials;
  final String? imageAsset;
  final String? imageUrl;

  /// ARGB colour for the initials background, for example `0xFF6C4CF1`.
  final int? backgroundValue;
  final bool verified;
  final bool online;
  final bool isFollowing;
  final FollowButtonStyle followLabel;
  final int? mutualFollowers;
  final String? views;
  final String followersCount;
  final String followingCount;
  final String postsCount;
  final String bio;
  final String location;

  CommunityCreator copyWith({
    bool? isFollowing,
    FollowButtonStyle? followLabel,
  }) {
    return CommunityCreator(
      id: id,
      name: name,
      handle: handle,
      role: role,
      initials: initials,
      imageAsset: imageAsset,
      imageUrl: imageUrl,
      backgroundValue: backgroundValue,
      verified: verified,
      online: online,
      isFollowing: isFollowing ?? this.isFollowing,
      followLabel: followLabel ?? this.followLabel,
      mutualFollowers: mutualFollowers,
      views: views,
      followersCount: followersCount,
      followingCount: followingCount,
      postsCount: postsCount,
      bio: bio,
      location: location,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        handle,
        role,
        initials,
        imageAsset,
        imageUrl,
        backgroundValue,
        verified,
        online,
        isFollowing,
        followLabel,
        mutualFollowers,
        views,
      ];
}

enum FollowButtonStyle { softFollow, softUnfollow, filledFollow }

/// Story shown on the "View Story" screen.
class CommunityStory extends Equatable {
  const CommunityStory({
    required this.creatorId,
    required this.creatorName,
    required this.creatorInitials,
    required this.timeAgo,
    required this.imageAsset,
    required this.songTitle,
    required this.songArtist,
    this.views = '',
    this.likes = '',
    this.comments = '',
  });

  final String creatorId;
  final String creatorName;
  final String creatorInitials;
  final String timeAgo;
  final String imageAsset;
  final String songTitle;
  final String songArtist;
  final String views;
  final String likes;
  final String comments;

  @override
  List<Object?> get props => [creatorId, creatorName, timeAgo];
}

/// One message row in the "Messages" screen.
class CommunityConversation extends Equatable {
  const CommunityConversation({
    required this.id,
    required this.name,
    required this.initials,
    required this.preview,
    required this.time,
    this.imageAsset,
    this.verified = false,
    this.online = false,
    this.isGroup = false,
    this.unread = 0,
    this.muted = false,
    this.unreadPreview = false,
  });

  final String id;
  final String name;
  final String initials;
  final String preview;
  final String time;
  final String? imageAsset;
  final bool verified;
  final bool online;
  final bool isGroup;
  final int unread;
  final bool muted;
  final bool unreadPreview;

  @override
  List<Object?> get props => [id, name, preview, time, unread];
}
