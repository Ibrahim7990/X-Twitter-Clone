import '../models/tweet_model.dart';
import '../models/user_model.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserModel user;

  final List<TweetModel> tweets;

  final bool isFollowing;

  final bool isOwnProfile;

  ProfileLoaded({
    required this.user,
    required this.tweets,
    required this.isFollowing,
    required this.isOwnProfile,
  });

  ProfileLoaded copyWith({
    UserModel? user,
    List<TweetModel>? tweets,
    bool? isFollowing,
    bool? isOwnProfile,
  }) {
    return ProfileLoaded(
      user: user ?? this.user,
      tweets: tweets ?? this.tweets,
      isFollowing: isFollowing ?? this.isFollowing,
      isOwnProfile: isOwnProfile ?? this.isOwnProfile,
    );
  }
}

class ProfileError extends ProfileState {
  final String message;

  ProfileError(this.message);
}
