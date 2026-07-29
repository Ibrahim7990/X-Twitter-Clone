import '../models/tweet_model.dart';

abstract class TweetDetailState {}

class TweetDetailInitial extends TweetDetailState {}

class TweetDetailLoading extends TweetDetailState {}

class TweetDetailLoaded extends TweetDetailState {
  final TweetModel tweet;

  TweetDetailLoaded(this.tweet);
}

class TweetDetailError extends TweetDetailState {
  final String message;

  TweetDetailError(this.message);
}