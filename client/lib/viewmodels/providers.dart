import 'package:client/repositories/tweet_repository.dart';
import 'package:client/repositories/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tweetRepositoryProvider = Provider<TweetRepository>(
  (ref) => TweetRepository(),
);
final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(),
);
