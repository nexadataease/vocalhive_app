// Feed state for 05 · Community Home (frame 2:243).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/home_seed.dart';
import '../../domain/models.dart';

class FeedState {
  const FeedState({
    required this.posts,
    this.filter = 'Trending',
    this.likedIds = const {},
    this.savedIds = const {},
    this.joinedGroupIds = const {},
    this.query = '',
  });

  final List<FeedPost> posts;
  final String filter;
  final Set<String> likedIds;
  final Set<String> savedIds;
  final Set<String> joinedGroupIds;
  final String query;

  FeedState copyWith({
    List<FeedPost>? posts,
    String? filter,
    Set<String>? likedIds,
    Set<String>? savedIds,
    Set<String>? joinedGroupIds,
    String? query,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      filter: filter ?? this.filter,
      likedIds: likedIds ?? this.likedIds,
      savedIds: savedIds ?? this.savedIds,
      joinedGroupIds: joinedGroupIds ?? this.joinedGroupIds,
      query: query ?? this.query,
    );
  }

  /// Posts after filter + search query are applied.
  List<FeedPost> get visiblePosts {
    Iterable<FeedPost> list = posts;
    switch (filter) {
      case 'Latest':
        list = posts;
      case 'Following':
        list = list.where((p) => p.isFollowing);
      case 'Events':
        list = list.where((p) => p.isEvent);
      case 'Trending':
      default:
        list = list;
    }
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where(
        (p) =>
            p.text.toLowerCase().contains(q) ||
            p.authorName.toLowerCase().contains(q) ||
            p.groupName.toLowerCase().contains(q) ||
            p.hashtags.any((h) => h.toLowerCase().contains(q)),
      );
    }
    return list.toList(growable: false);
  }
}

final feedControllerProvider = NotifierProvider<FeedController, FeedState>(
  FeedController.new,
);

class FeedController extends Notifier<FeedState> {
  @override
  FeedState build() => const FeedState(posts: HomeSeed.posts);

  void setFilter(String filter) => state = state.copyWith(filter: filter);

  void setQuery(String query) => state = state.copyWith(query: query);

  void toggleLike(String postId) {
    final next = Set<String>.from(state.likedIds);
    if (!next.remove(postId)) next.add(postId);
    state = state.copyWith(likedIds: next);
  }

  void toggleSave(String postId) {
    final next = Set<String>.from(state.savedIds);
    if (!next.remove(postId)) next.add(postId);
    state = state.copyWith(savedIds: next);
  }

  void toggleJoin(String groupId) {
    final next = Set<String>.from(state.joinedGroupIds);
    if (!next.remove(groupId)) next.add(groupId);
    state = state.copyWith(joinedGroupIds: next);
  }

  void hidePost(String postId) {
    state = state.copyWith(
      posts: state.posts.where((p) => p.id != postId).toList(growable: false),
    );
  }

  void addPost({
    required String text,
    String? imageAsset,
    String audience = 'Community',
    List<String> hashtags = const [],
  }) {
    final post = FeedPost(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      authorName: 'You',
      authorHandle: '@you',
      timeAgo: 'Just now',
      groupName: audience,
      text: text.trim(),
      verified: false,
      likes: 0,
      comments: 0,
      shares: 0,
      avatarAsset: HomeSeed.userAvatar,
      imageAsset: imageAsset,
      isFollowing: true,
      hashtags: hashtags,
    );
    state = state.copyWith(posts: [post, ...state.posts], filter: 'Latest');
  }
}

final storiesProvider = NotifierProvider<StoriesController, List<StoryItem>>(
  StoriesController.new,
);

class StoriesController extends Notifier<List<StoryItem>> {
  @override
  List<StoryItem> build() => HomeSeed.stories;

  /// Local session state only. No upload is sent to a backend.
  void addStory(String caption) {
    final text = caption.trim().isEmpty ? 'My story' : caption.trim();
    final story = StoryItem(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      name: 'My Story',
      label: 'My Story',
      avatarAsset: HomeSeed.userAvatar,
      isOwn: true,
    );
    state = [
      ...state.where((s) => !s.isOwn),
      story,
    ];
    if (text.isNotEmpty) {
      // caption is kept in the story label list for the viewer
      _captions[story.id] = text;
    }
  }

  final Map<String, String> _captions = {};

  String captionFor(String id) => _captions[id] ?? '';

  /// Story ids that are not the Add Story card.
  List<StoryItem> get viewable => state.where((s) => !s.isAdd).toList();
}

final featuredGroupsProvider = Provider<List<FeaturedGroup>>(
  (ref) => HomeSeed.groups,
);

final reelsProvider = Provider<List<Reel>>((ref) => HomeSeed.reels);

final liveStreamsProvider = Provider<List<LiveStream>>(
  (ref) => HomeSeed.liveStreams,
);

final conversationsProvider = Provider<List<Conversation>>(
  (ref) => HomeSeed.conversations,
);

final notificationsProvider =
    NotifierProvider<NotificationsController, List<VhNotification>>(
  NotificationsController.new,
);

class NotificationsController extends Notifier<List<VhNotification>> {
  @override
  List<VhNotification> build() => HomeSeed.notifications;

  void markAllRead() {
    state = [
      for (final n in state)
        VhNotification(
          id: n.id,
          title: n.title,
          body: n.body,
          time: n.time,
          icon: n.icon,
          section: n.section,
        ),
    ];
  }
}

final unreadNotificationsProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => n.unread).length,
);

final followingFilterProvider = NotifierProvider<FollowingFilter, String>(
  FollowingFilter.new,
);

class FollowingFilter extends Notifier<String> {
  @override
  String build() => 'Following';
  void set(String v) => state = v;
}
