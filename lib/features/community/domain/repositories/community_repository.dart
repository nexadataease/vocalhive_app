import '../entities/community_models.dart';

/// Data for the community frames: Home, Following, Music, Messages, stories
/// and posts.
abstract interface class CommunityRepository {
  /// Featured creator profile on the Music screen.
  CommunityCreator get featuredCreator;

  /// "Trending Now" creators on the Community Home screen.
  List<CommunityCreator> get trendingCreators;

  /// "People You Follow" accounts on the Following screen.
  List<CommunityCreator> get followingCreators;

  /// The story opened by the "View Story" screen.
  CommunityStory get featuredStory;

  /// Recent conversations on the Messages screen.
  List<CommunityConversation> get conversations;
}
