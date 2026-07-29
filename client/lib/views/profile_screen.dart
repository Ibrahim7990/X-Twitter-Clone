import 'package:client/viewmodels/auth_viewmodel.dart';
import 'package:client/views/auth/login_screen.dart';
import 'package:client/views/tweet_detail_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/profile_state.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../widgets/loading_tweet.dart';
import '../../widgets/tweet_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final int userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider(widget.userId));

    return Scaffold(
      backgroundColor: Colors.black,

      body: Builder(
        builder: (_) {
          if (state is ProfileLoading) {
            return ListView(
              children: const [
                SizedBox(height: 110),

                LoadingTweet(),

                LoadingTweet(),

                LoadingTweet(),
              ],
            );
          }

          if (state is ProfileError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.grey),

                  const SizedBox(height: 16),

                  Text(
                    state.message,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  FilledButton(
                    onPressed: () {
                      ref
                          .read(
                            profileViewModelProvider(widget.userId).notifier,
                          )
                          .refresh();
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          if (state is! ProfileLoaded) {
            return const SizedBox.shrink();
          }

          final profile = state;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 210,

                pinned: true,

                stretch: true,

                elevation: 0,

                backgroundColor: Colors.black,

                leading: IconButton(
                  icon: const Icon(CupertinoIcons.back),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  if (profile.isOwnProfile)
                    IconButton(
                      icon: const Icon(CupertinoIcons.square_arrow_left),
                      onPressed: () async {
                        await ref.read(authViewModelProvider.notifier).logout();
                        if (!context.mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                ],

                title: AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    profile.user.username,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                ),

                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Banner
                      Container(
                        height: 160,
                        width: double.infinity,
                        color: const Color(0xff1D9BF0),
                        child:
                            (profile.user.avatar != null &&
                                profile.user.avatar!.isNotEmpty)
                            ? Image.network(
                                profile.user.avatar!,
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),

                      // Avatar
                      Positioned(
                        left: 16,
                        bottom: -38,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 42,
                            backgroundColor: const Color(0xff2F3336),
                            backgroundImage:
                                profile.user.avatar != null &&
                                    profile.user.avatar!.isNotEmpty
                                ? NetworkImage(profile.user.avatar!)
                                : null,
                            child:
                                (profile.user.avatar == null ||
                                    profile.user.avatar!.isEmpty)
                                ? const Icon(
                                    CupertinoIcons.person_fill,
                                    size: 42,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 48, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          height: 36,
                          child: profile.isOwnProfile
                              ? OutlinedButton(
                                  onPressed: () {
                                    // Edit profile later
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Color(0xff536471),
                                    ),
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text("Edit profile"),
                                )
                              : FilledButton(
                                  onPressed: () async {
                                    final notifier = ref.read(
                                      profileViewModelProvider(
                                        widget.userId,
                                      ).notifier,
                                    );

                                    if (profile.isFollowing) {
                                      await notifier.unfollow();
                                    } else {
                                      await notifier.follow();
                                    }
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: profile.isFollowing
                                        ? Colors.transparent
                                        : Colors.white,
                                    foregroundColor: profile.isFollowing
                                        ? Colors.white
                                        : Colors.black,
                                    side: profile.isFollowing
                                        ? const BorderSide(
                                            color: Color(0xff536471),
                                          )
                                        : BorderSide.none,
                                  ),
                                  child: Text(
                                    profile.isFollowing
                                        ? "Following"
                                        : "Follow",
                                  ),
                                ),
                        ),
                      ),

                      Text(
                        profile.user.username,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        "@${profile.user.username.toLowerCase()}",
                        style: const TextStyle(
                          color: Color(0xff71767B),
                          fontSize: 15,
                        ),
                      ),

                      if (profile.user.bio != null &&
                          profile.user.bio!.isNotEmpty) ...[
                        const SizedBox(height: 16),

                        Text(
                          profile.user.bio!,
                          style: const TextStyle(fontSize: 15, height: 1.35),
                        ),
                      ],

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          const Icon(
                            CupertinoIcons.calendar,
                            size: 16,
                            color: Color(0xff71767B),
                          ),

                          const SizedBox(width: 6),

                          Text(
                            "Joined ${profile.user.createdAt?.year ?? '—'}",
                            style: const TextStyle(color: Color(0xff71767B)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Text(
                            "${profile.user.followingCount}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),

                          const SizedBox(width: 4),

                          const Text(
                            "Following",
                            style: TextStyle(color: Color(0xff71767B)),
                          ),

                          const SizedBox(width: 20),

                          Text(
                            "${profile.user.followersCount}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),

                          const SizedBox(width: 4),

                          const Text(
                            "Followers",
                            style: TextStyle(color: Color(0xff71767B)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      const Divider(color: Color(0xff2F3336), height: 1),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 24),

                sliver: profile.tweets.isEmpty
                    ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  CupertinoIcons.text_bubble,
                                  size: 70,
                                  color: Color(0xff71767B),
                                ),

                                const SizedBox(height: 20),

                                const Text(
                                  "No posts yet",
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  profile.isOwnProfile
                                      ? "When you post something, it'll appear here."
                                      : "${profile.user.username} hasn't posted anything yet.",
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xff71767B),
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final tweet = profile.tweets[index];

                          return Column(
                            children: [
                              TweetCard(
                                tweet: tweet,

                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TweetDetailScreen(tweetId: tweet.id),
                                    ),
                                  );
                                },

                                onReply: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TweetDetailScreen(tweetId: tweet.id),
                                    ),
                                  );
                                },

                                onLike: () async {
                                  try {
                                    await ref
                                        .read(
                                          profileViewModelProvider(
                                            widget.userId,
                                          ).notifier,
                                        )
                                        .likeTweet(tweet.id);
                                  } catch (e) {
                                    if (!mounted) return;

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst(
                                            "Exception: ",
                                            "",
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                },

                                onUnlike: () async {
                                  try {
                                    await ref
                                        .read(
                                          profileViewModelProvider(
                                            widget.userId,
                                          ).notifier,
                                        )
                                        .unlikeTweet(tweet.id);
                                  } catch (e) {
                                    if (!mounted) return;

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst(
                                            "Exception: ",
                                            "",
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                },

                                onProfileTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProfileScreen(
                                        userId: tweet.author.id,
                                      ),
                                    ),
                                  );
                                },
                              ),

                              const Divider(
                                height: 1,
                                color: Color(0xff2F3336),
                              ),
                            ],
                          );
                        }, childCount: profile.tweets.length),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
