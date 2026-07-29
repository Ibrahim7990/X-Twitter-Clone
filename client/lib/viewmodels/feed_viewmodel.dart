import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../core/feed_state.dart';
import '../repositories/tweet_repository.dart';

final tweetRepositoryProvider = Provider<TweetRepository>((ref) {
  return TweetRepository();
});

final feedViewModelProvider = StateNotifierProvider<FeedViewModel, FeedState>((
  ref,
) {
  return FeedViewModel(ref.read(tweetRepositoryProvider));
});

class FeedViewModel extends StateNotifier<FeedState> {
  final TweetRepository _repository;

  FeedViewModel(this._repository) : super(FeedInitial());

  Future<void> getFeed() async {
    if (state is! FeedLoaded) {
      state = FeedLoading();
    }

    try {
      final tweets = await _repository.getFeed();
      state = FeedLoaded(tweets);
    } catch (e) {
      state = FeedError(e.toString());
    }
  }

  Future<void> createTweet({required String content, String? image}) async {
    try {
      await _repository.createTweet(content: content, image: image);

      await getFeed();
    } catch (e) {
      state = FeedError(e.toString());
    }
  }

  Future<void> deleteTweet(int tweetId) async {
    try {
      await _repository.deleteTweet(tweetId);

      await getFeed();
    } catch (e) {
      state = FeedError(e.toString());
    }
  }

  Future<void> likeTweet(int tweetId) async {
    try {
      await _repository.likeTweet(tweetId);

      await getFeed();
    } catch (e) {
      state = FeedError(e.toString());
    }
  }

  Future<void> unlikeTweet(int tweetId) async {
    try {
      await _repository.unlikeTweet(tweetId);

      await getFeed();
    } catch (e) {
      state = FeedError(e.toString());
    }
  }

  Future<void> refresh() async {
    await getFeed();
  }
}
