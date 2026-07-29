import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tweet_detail_state.dart';
import '../../viewmodels/tweet_detail_viewmodel.dart';
import '../../widgets/loading_tweet.dart';
import '../../widgets/tweet_card.dart';

class TweetDetailScreen extends ConsumerStatefulWidget {
  final int tweetId;

  const TweetDetailScreen({super.key, required this.tweetId});

  @override
  ConsumerState<TweetDetailScreen> createState() => _TweetDetailScreenState();
}

class _TweetDetailScreenState extends ConsumerState<TweetDetailScreen> {
  final TextEditingController _replyController = TextEditingController();

  final FocusNode _replyFocusNode = FocusNode();

  bool _isReplying = false;
  @override
  void dispose() {
    _replyController.dispose();
    _replyFocusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    _replyController.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tweetDetailViewModelProvider(widget.tweetId));

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Post",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: Builder(
        builder: (_) {
          if (state is TweetDetailLoading) {
            return ListView(
              children: const [
                LoadingTweet(),
                Divider(height: 1, color: Color(0xff2F3336)),
                LoadingTweet(),
                LoadingTweet(),
              ],
            );
          }

          if (state is TweetDetailError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.grey, size: 60),

                  const SizedBox(height: 16),

                  Text(
                    state.message,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  FilledButton(
                    onPressed: () {
                      ref.invalidate(
                        tweetDetailViewModelProvider(widget.tweetId),
                      );
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          if (state is TweetDetailLoaded) {
            final tweet = state.tweet;

            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: 1 + (tweet.replies?.length ?? 0),
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: Color(0xff2F3336)),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return TweetCard(
                          tweet: tweet,

                          onLike: () async {
                            await ref
                                .read(
                                  tweetDetailViewModelProvider(
                                    widget.tweetId,
                                  ).notifier,
                                )
                                .like();
                          },

                          onUnlike: () async {
                            await ref
                                .read(
                                  tweetDetailViewModelProvider(
                                    widget.tweetId,
                                  ).notifier,
                                )
                                .unlike();
                          },

                          onReply: () {
                            _replyFocusNode.requestFocus();
                          },

                          onShare: () {
                            // Share later
                          },

                          onMore: () {
                            // Bottom sheet later
                          },
                        );
                      }

                      final reply = tweet.replies![index - 1];

                      return TweetCard(
                        tweet: reply,

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TweetDetailScreen(tweetId: reply.id),
                            ),
                          );
                        },

                        onLike: () async {
                          await ref
                              .read(
                                tweetDetailViewModelProvider(
                                  widget.tweetId,
                                ).notifier,
                              )
                              .likeReply(reply.id);
                        },

                        onUnlike: () async {
                          await ref
                              .read(
                                tweetDetailViewModelProvider(
                                  widget.tweetId,
                                ).notifier,
                              )
                              .unlikeReply(reply.id);
                        },

                        onReply: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TweetDetailScreen(tweetId: reply.id),
                            ),
                          );
                        },

                        onShare: () {},

                        onMore: () {},
                      );
                    },
                  ),
                ),

                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      border: Border(top: BorderSide(color: Color(0xff2F3336))),
                    ),

                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(0xff1D9BF0),
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: TextField(
                            controller: _replyController,

                            focusNode: _replyFocusNode,

                            keyboardType: TextInputType.multiline,

                            textCapitalization: TextCapitalization.sentences,

                            minLines: 1,

                            maxLines: 5,

                            cursorColor: const Color(0xff1D9BF0),

                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),

                            decoration: const InputDecoration(
                              border: InputBorder.none,

                              hintText: "Post your reply",

                              hintStyle: TextStyle(color: Color(0xff71767B)),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        IconButton(
                          onPressed:
                              _replyController.text.trim().isEmpty ||
                                  _isReplying
                              ? null
                              : () async {
                                  final content = _replyController.text.trim();

                                  if (content.isEmpty) {
                                    return;
                                  }

                                  setState(() {
                                    _isReplying = true;
                                  });

                                  try {
                                    await ref
                                        .read(
                                          tweetDetailViewModelProvider(
                                            widget.tweetId,
                                          ).notifier,
                                        )
                                        .reply(content: content);

                                    _replyController.clear();

                                    FocusScope.of(context).unfocus();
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
                                  } finally {
                                    if (mounted) {
                                      setState(() {
                                        _isReplying = false;
                                      });
                                    }
                                  }
                                },
                          icon: _isReplying
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xff1D9BF0),
                                  ),
                                )
                              : const Icon(
                                  Icons.send_rounded,
                                  color: Color(0xff1D9BF0),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
