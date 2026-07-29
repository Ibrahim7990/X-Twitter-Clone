class UserModel {
  final int id;
  final String username;
  final String? email;
  final String? bio;
  final String? avatar;
  final bool isVerified;
  final DateTime? createdAt;

  final int followersCount;
  final int followingCount;
  final int tweetsCount;
  final bool isFollowing;

  UserModel({
    required this.id,
    required this.username,
    this.email,
    this.bio,
    this.avatar,
    required this.isVerified,
    this.createdAt,
    this.followersCount = 0,
    this.followingCount = 0,
    this.tweetsCount = 0,
    this.isFollowing = false,
  });
  UserModel copyWith({
    int? id,
    String? username,
    String? email,
    String? bio,
    String? avatar,
    bool? isVerified,
    int? followersCount,
    int? followingCount,
    int? tweetsCount,
    bool? isFollowing,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      avatar: avatar ?? this.avatar,
      isVerified: isVerified ?? this.isVerified,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      tweetsCount: tweetsCount ?? this.tweetsCount,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final count = json['_count'];

    return UserModel(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      bio: json['bio'],
      avatar: json['avatar'],
      isVerified: json['isVerified'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      followersCount: count?['followers'] ?? 0,
      followingCount: count?['following'] ?? 0,
      tweetsCount: count?['tweets'] ?? 0,
      isFollowing: json["isFollowing"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'bio': bio,
      'avatar': avatar,
      'isVerified': isVerified,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
