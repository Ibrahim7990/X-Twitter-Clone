import 'package:client/core/auth_state.dart';
import 'package:client/viewmodels/auth_viewmodel.dart';
import 'package:client/views/discovery_screen.dart';
import 'package:client/views/profile_screen.dart';
import 'package:client/views/tweet_detail_screen.dart';
import 'package:client/widgets/compose_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../viewmodels/feed_viewmodel.dart';
import '../../widgets/compose_fab.dart';
import '../../core/feed_state.dart';
import '../../widgets/feed_app_bar.dart';
import '../../widgets/loading_tweet.dart';
import '../../widgets/tweet_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(feedViewModelProvider.notifier).getFeed();
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      // Infinite pagination will be added later
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedViewModelProvider);

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: FeedAppBar(),

      floatingActionButton: ComposeFAB(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ComposeScreen()),
          );
        },
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,

        backgroundColor: Colors.black,

        indicatorColor: Colors.transparent,

        elevation: 0,

        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,

        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });

          switch (index) {
            case 0:
              // Home — already here, no navigation needed
              break;
            case 1:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DiscoveryScreen()),
              );
              break;
            case 2:
              // Notifications — not built yet
              break;
            case 3:
              final authState = ref.read(authViewModelProvider);
              if (authState is AuthAuthenticated) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(userId: authState.user.id),
                  ),
                );
              }
              break;
          }
        },

        destinations: const [
          NavigationDestination(
            selectedIcon: Icon(CupertinoIcons.house_fill),
            icon: Icon(CupertinoIcons.house),
            label: "",
          ),

          NavigationDestination(
            selectedIcon: Icon(CupertinoIcons.search),
            icon: Icon(CupertinoIcons.search),
            label: "",
          ),

          NavigationDestination(
            selectedIcon: Icon(CupertinoIcons.bell_fill),
            icon: Icon(CupertinoIcons.bell),
            label: "",
          ),

          NavigationDestination(
            selectedIcon: Icon(CupertinoIcons.person_fill),
            icon: Icon(CupertinoIcons.person),
            label: "",
          ),
        ],
      ),

      body: RefreshIndicator(
        color: const Color(0xff1D9BF0),

        backgroundColor: const Color(0xff16181C),

        onRefresh: () async {
          await ref.read(feedViewModelProvider.notifier).getFeed();
        },

        child: Builder(
          builder: (_) {
            if (state is FeedLoading) {
              return ListView.builder(
                itemCount: 6,
                itemBuilder: (_, __) => const LoadingTweet(),
              );
            }

            if (state is FeedError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.grey,
                    ),

                    const SizedBox(height: 16),

                    Text(state.message, textAlign: TextAlign.center),

                    const SizedBox(height: 20),

                    FilledButton(
                      onPressed: () {
                        ref.read(feedViewModelProvider.notifier).getFeed();
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              );
            }

            if (state is FeedLoaded) {
              if (state.tweets.isEmpty) {
                return const Center(
                  child: Text(
                    "Your timeline is empty.",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return ListView.separated(
                controller: _scrollController,

                physics: const AlwaysScrollableScrollPhysics(),

                itemCount: state.tweets.length,

                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: Color(0xff2F3336)),

                itemBuilder: (context, index) {
                  final tweet = state.tweets[index];

                  return TweetCard(
                    tweet: tweet,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TweetDetailScreen(tweetId: tweet.id),
                        ),
                      );
                    },

                    onReply: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TweetDetailScreen(tweetId: tweet.id),
                        ),
                      );
                    },

                    onLike: () async {
                      await ref
                          .read(feedViewModelProvider.notifier)
                          .likeTweet(tweet.id);
                    },

                    onUnlike: () async {
                      await ref
                          .read(feedViewModelProvider.notifier)
                          .unlikeTweet(tweet.id);
                    },

                    onShare: () {
                      // Share package later
                    },
                    onProfileTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProfileScreen(userId: tweet.author.id),
                        ),
                      );
                    },

                    onMore: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: const Color(0xff16181C),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        builder: (_) {
                          return SafeArea(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(
                                    Icons.bookmark_border,
                                    color: Colors.white,
                                  ),
                                  title: const Text(
                                    "Bookmark",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  onTap: () => Navigator.pop(context),
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.link,
                                    color: Colors.white,
                                  ),
                                  title: const Text(
                                    "Copy link",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  onTap: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
