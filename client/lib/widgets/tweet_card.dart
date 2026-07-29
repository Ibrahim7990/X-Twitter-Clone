import 'package:flutter/material.dart';

import '../models/tweet_model.dart';

class TweetCard extends StatelessWidget {
  final TweetModel tweet;
  final VoidCallback? onTap;
  final VoidCallback? onReply;
  final VoidCallback? onLike;
  final VoidCallback? onUnlike;
  final VoidCallback? onShare;
  final VoidCallback? onMore;
  final VoidCallback? onProfileTap;

  const TweetCard({
    super.key,
    required this.tweet,
    this.onTap,
    this.onReply,
    this.onLike,
    this.onUnlike,
    this.onShare,
    this.onMore,
    this.onProfileTap,
  });
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.white.withOpacity(.04),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onProfileTap,
                behavior: HitTestBehavior.opaque,
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xff1D9BF0),
                  backgroundImage: tweet.author.avatar != null
                      ? NetworkImage(tweet.author.avatar!)
                      : null,
                  child: tweet.author.avatar == null
                      ? Text(
                          tweet.author.username[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            tweet.author.username,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        if (tweet.author.isVerified)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.verified,
                              size: 18,
                              color: Color(0xff1D9BF0),
                            ),
                          ),

                        const SizedBox(width: 6),

                        Expanded(
                          child: Text(
                            "@${tweet.author.username} · ${_timeAgo(tweet.createdAt)}",
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xff71767B),
                            ),
                          ),
                        ),

                        IconButton(
                          onPressed: onMore,
                          splashRadius: 18,
                          icon: const Icon(
                            Icons.more_horiz,
                            size: 20,
                            color: Color(0xff71767B),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),
                    if (tweet.content.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SelectableText(
                          tweet.content,
                          style: const TextStyle(
                            fontSize: 15.5,
                            height: 1.35,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),

                    if (tweet.image != null && tweet.image!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(
                            tweet.image!,
                            fit: BoxFit.cover,

                            loadingBuilder: (context, child, progress) {
                              if (progress == null) {
                                return child;
                              }

                              return Container(
                                color: const Color(0xff16181C),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xff1D9BF0),
                                  ),
                                ),
                              );
                            },

                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: const Color(0xff16181C),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.broken_image_outlined,
                                  color: Color(0xff71767B),
                                  size: 42,
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                    const SizedBox(height: 14),

                    const Divider(
                      color: Color(0xff2F3336),
                      thickness: .4,
                      height: 1,
                    ),

                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _ActionButton(
                          icon: Icons.mode_comment_outlined,
                          label: tweet.repliesCount.toString(),
                          color: const Color(0xff1D9BF0),
                          onTap: onReply,
                        ),

                        _ActionButton(
                          icon: Icons.repeat,
                          label: "0",
                          color: const Color(0xff00BA7C),
                          onTap: () {
                            // Repost later
                          },
                        ),

                        _ActionButton(
                          icon: tweet.isLiked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          label: tweet.likesCount.toString(),
                          color: const Color(0xffF91880),
                          onTap: tweet.isLiked ? onUnlike : onLike,
                        ),

                        _ActionButton(
                          icon: Icons.bar_chart_rounded,
                          label: "0",
                          color: const Color(0xff1D9BF0),
                          onTap: () {},
                        ),

                        _ActionButton(
                          icon: Icons.ios_share_outlined,
                          onTap: onShare,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String? label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    super.key,
    required this.icon,
    this.label,
    this.onTap,
    this.color = const Color(0xff71767B),
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final color = hovering ? widget.color : const Color(0xff71767B);

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          hovering = true;
        });
      },
      onExit: (_) {
        setState(() {
          hovering = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hovering
                    ? widget.color.withOpacity(.15)
                    : Colors.transparent,
              ),
              child: Icon(widget.icon, size: 18, color: color),
            ),

            if (widget.label != null) ...[
              const SizedBox(width: 4),

              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: TextStyle(color: color, fontSize: 13),
                child: Text(widget.label!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _timeAgo(DateTime dt) {
  final diff = DateTime.now().difference(dt.toLocal());

  if (diff.inSeconds < 60) return '${diff.inSeconds}s';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';

  final local = dt.toLocal();
  return '${local.month}/${local.day}/${local.year % 100}';
}
