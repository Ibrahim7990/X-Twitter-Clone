import '../models/tweet_model.dart';

abstract class FeedState {}

class FeedInitial extends FeedState {}

class FeedLoading extends FeedState {}

class FeedLoaded extends FeedState {
  final List<TweetModel> tweets;

  FeedLoaded(this.tweets);
}

class FeedError extends FeedState {
  final String message;

  FeedError(this.message);
}