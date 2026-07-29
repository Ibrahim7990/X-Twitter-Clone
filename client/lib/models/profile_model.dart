import 'user_model.dart';
import 'tweet_model.dart';

class ProfileModel {
  final UserModel user;

  final List<TweetModel> tweets;

  final bool isFollowing;

  final bool isOwnProfile;

  const ProfileModel({
    required this.user,
    required this.tweets,
    required this.isFollowing,
    required this.isOwnProfile,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      user: UserModel.fromJson(json['user']),

      tweets: (json['tweets'] as List)
          .map((e) => TweetModel.fromJson(e))
          .toList(),

      isFollowing: json['isFollowing'] ?? false,

      isOwnProfile: json['isOwnProfile'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),

      'tweets': tweets.map((e) => e.toJson()).toList(),

      'isFollowing': isFollowing,

      'isOwnProfile': isOwnProfile,
    };
  }

  ProfileModel copyWith({
    UserModel? user,
    List<TweetModel>? tweets,
    bool? isFollowing,
    bool? isOwnProfile,
  }) {
    return ProfileModel(
      user: user ?? this.user,

      tweets: tweets ?? this.tweets,

      isFollowing: isFollowing ?? this.isFollowing,

      isOwnProfile: isOwnProfile ?? this.isOwnProfile,
    );
  }
}
