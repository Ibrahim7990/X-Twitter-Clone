import 'package:flutter_riverpod/legacy.dart';
import 'feed_viewmodel.dart';
import '../core/tweet_detail_state.dart';
import '../repositories/tweet_repository.dart';

final tweetDetailViewModelProvider = StateNotifierProvider.autoDispose
    .family<TweetDetailViewModel, TweetDetailState, int>((ref, tweetId) {
      return TweetDetailViewModel(ref.read(tweetRepositoryProvider), tweetId);
    });

class TweetDetailViewModel extends StateNotifier<TweetDetailState> {
  final TweetRepository _repository;
  final int tweetId;

  TweetDetailViewModel(this._repository, this.tweetId)
    : super(TweetDetailInitial()) {
    getTweet();
  }

  Future<void> getTweet() async {
    if (state is! TweetDetailLoaded) {
      state = TweetDetailLoading();
    }

    try {
      final tweet = await _repository.getTweet(tweetId);
      state = TweetDetailLoaded(tweet);
    } catch (e) {
      state = TweetDetailError(
        e is Exception
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Something went wrong.',
      );
    }
  }

  Future<void> reply({required String content, String? image}) async {
    try {
      await _repository.replyToTweet(
        tweetId: tweetId,
        content: content,
        image: image,
      );

      await getTweet();
    } catch (e) {
      state = TweetDetailError(
        e is Exception
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Something went wrong.',
      );
    }
  }

  Future<void> like() async {
    try {
      await _repository.likeTweet(tweetId);
      await getTweet();
    } catch (e) {
      state = TweetDetailError(
        e is Exception
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Something went wrong.',
      );
    }
  }

  Future<void> unlike() async {
    try {
      await _repository.unlikeTweet(tweetId);
      await getTweet();
    } catch (e) {
      state = TweetDetailError(
        e is Exception
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Something went wrong.',
      );
    }
  }

  Future<void> likeReply(int replyId) async {
    if (state is! TweetDetailLoaded) return;
    final current = state as TweetDetailLoaded;
    final tweet = current.tweet;

    final updatedReplies = tweet.replies?.map((r) {
      if (r.id != replyId) return r;
      return r.copyWith(isLiked: true, likesCount: r.likesCount + 1);
    }).toList();

    state = TweetDetailLoaded(tweet.copyWith(replies: updatedReplies));

    try {
      await _repository.likeTweet(replyId);
    } catch (e) {
      state = current;
      rethrow;
    }
  }

  Future<void> unlikeReply(int replyId) async {
    if (state is! TweetDetailLoaded) return;
    final current = state as TweetDetailLoaded;
    final tweet = current.tweet;

    final updatedReplies = tweet.replies?.map((r) {
      if (r.id != replyId) return r;
      return r.copyWith(isLiked: false, likesCount: r.likesCount - 1);
    }).toList();

    state = TweetDetailLoaded(tweet.copyWith(replies: updatedReplies));

    try {
      await _repository.unlikeTweet(replyId);
    } catch (e) {
      state = current;
      rethrow;
    }
  }

  Future<void> refresh() async {
    await getTweet();
  }
}
