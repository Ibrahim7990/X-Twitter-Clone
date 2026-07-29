import 'user_model.dart';

class TweetModel {
  final int id;
  final String content;
  final String? image;

  final DateTime createdAt;
  final DateTime updatedAt;

  final int authorId;
  final UserModel author;

  final int likesCount;
  final int repliesCount;
  final bool isLiked;

  final int? parentId;
  final List<TweetModel>? replies;
  TweetModel({
    required this.id,
    required this.content,
    this.image,
    required this.createdAt,
    required this.updatedAt,
    required this.authorId,
    required this.author,
    required this.likesCount,
    required this.repliesCount,
    required this.isLiked,
    this.parentId,
    this.replies
  });
  TweetModel copyWith({
    int? id,
    String? content,
    String? image,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? authorId,
    UserModel? author,
    int? likesCount,
    int? repliesCount,
    bool? isLiked,
    int? parentId,
    List<TweetModel>? replies
  }) {
    return TweetModel(
      id: id ?? this.id,
      content: content ?? this.content,
      image: image ?? this.image,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      authorId: authorId ?? this.authorId,
      author: author ?? this.author,
      likesCount: likesCount ?? this.likesCount,
      repliesCount: repliesCount ?? this.repliesCount,
      isLiked: isLiked ?? this.isLiked,
      parentId: parentId ?? this.parentId,
      replies: replies ?? this.replies,
    );
  }

  factory TweetModel.fromJson(Map<String, dynamic> json) {
    final count = json['_count'];

    return TweetModel(
      id: json['id'],
      content: json['content'],
      image: json['image'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      authorId: json['authorId'],
      author: UserModel.fromJson(json['author']),
      likesCount: count?['likes'] ?? 0,
      repliesCount: count?['replies'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      parentId: json['parentId'],
      replies: json['replies'] != null
          ? List<TweetModel>.from(
              json['replies'].map((e) => TweetModel.fromJson(e)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'image': image,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'authorId': authorId,
      'author': author.toJson(),
      'isLiked': isLiked,
      'parentId': parentId,
      '_count': {'likes': likesCount, 'replies': repliesCount},
    };
  }
}
