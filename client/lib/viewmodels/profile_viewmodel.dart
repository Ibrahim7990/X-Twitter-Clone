import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../core/profile_state.dart';
import '../repositories/user_repository.dart';
import '../repositories/tweet_repository.dart';
import '../viewmodels/feed_viewmodel.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});



final profileViewModelProvider = StateNotifierProvider.autoDispose
    .family<ProfileViewModel, ProfileState, int>((ref, userId) {
      return ProfileViewModel(
        ref.read(userRepositoryProvider),
        userId,
        ref.read(tweetRepositoryProvider),
      );
    });

class ProfileViewModel extends StateNotifier<ProfileState> {
  final UserRepository _repository;
  final TweetRepository _tweetRepository;
  final int _userId;

  ProfileViewModel(this._repository, this._userId, this._tweetRepository)
    : super(ProfileLoading()) {
    getProfile();
  }

  Future<void> getProfile() async {
    try {
      final profile = await _repository.getProfile(_userId);

      state = ProfileLoaded(
        user: profile.user,
        tweets: profile.tweets,
        isFollowing: profile.isFollowing,
        isOwnProfile: profile.isOwnProfile,
      );
    } catch (e) {
      state = ProfileError(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  Future<void> refresh() async {
    await getProfile();
  }

  Future<void> follow() async {
    if (state is! ProfileLoaded) return;
    final current = state as ProfileLoaded;

    state = current.copyWith(
      isFollowing: true,
      user: current.user.copyWith(
        followersCount: current.user.followersCount + 1,
      ),
    );

    try {
      await _repository.followUser(_userId);
    } catch (e) {
      state = current;
      rethrow; // let the calling widget's onPressed catch this and show a SnackBar
    }
  }

  Future<void> unfollow() async {
    if (state is! ProfileLoaded) return;

    final current = state as ProfileLoaded;

    // Optimistic update
    state = current.copyWith(
      isFollowing: false,
      user: current.user.copyWith(
        followersCount: current.user.followersCount - 1,
      ),
    );

    try {
      await _repository.unfollowUser(_userId);
    } catch (e) {
      state = current;
      rethrow; // let the calling widget's onPressed catch this and show a SnackBar
    }
  }

  Future<void> likeTweet(int tweetId) async {
    if (state is! ProfileLoaded) return;

    final current = state as ProfileLoaded;

    final updatedTweets = current.tweets.map((tweet) {
      if (tweet.id != tweetId) return tweet;

      return tweet.copyWith(isLiked: true, likesCount: tweet.likesCount + 1);
    }).toList();

    state = current.copyWith(tweets: updatedTweets);

    try {
      await _tweetRepository.likeTweet(tweetId);
    } catch (e) {
      // Roll back
      state = current;
      rethrow;
    }
  }

  Future<void> unlikeTweet(int tweetId) async {
    if (state is! ProfileLoaded) return;

    final current = state as ProfileLoaded;

    final updatedTweets = current.tweets.map((tweet) {
      if (tweet.id != tweetId) return tweet;

      return tweet.copyWith(
        isLiked: false,
        likesCount: tweet.likesCount > 0 ? tweet.likesCount - 1 : 0,
      );
    }).toList();

    state = current.copyWith(tweets: updatedTweets);

    try {
      await _tweetRepository.unlikeTweet(tweetId);
    } catch (e) {
      // Roll back
      state = current;
      rethrow;
    }
  }
}
