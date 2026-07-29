import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../viewmodels/feed_viewmodel.dart';

class ComposeScreen extends ConsumerStatefulWidget {
  const ComposeScreen({super.key});

  @override
  ConsumerState<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends ConsumerState<ComposeScreen> {
  final TextEditingController _controller = TextEditingController();

  final FocusNode _focusNode = FocusNode();

  bool _isPosting = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });

    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canPost = _controller.text.trim().isNotEmpty && !_isPosting;

    return Scaffold(
      backgroundColor: Colors.black,

      resizeToAvoidBottomInset: true,

      appBar: AppBar(
        backgroundColor: Colors.black,

        elevation: 0,

        scrolledUnderElevation: 0,

        leadingWidth: 72,

        leading: TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(
            "Cancel",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton(
              onPressed: canPost
                  ? () async {
                      final content = _controller.text.trim();

                      if (content.isEmpty) return;

                      if (content.length > 280) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Tweets cannot exceed 280 characters.",
                            ),
                          ),
                        );
                        return;
                      }

                      setState(() {
                        _isPosting = true;
                      });

                      try {
                        await ref
                            .read(feedViewModelProvider.notifier)
                            .createTweet(content: content);

                        if (!mounted) return;

                        Navigator.pop(context);
                      } catch (e) {
                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              e.toString().replaceFirst("Exception: ", ""),
                            ),
                          ),
                        );
                      } finally {
                        if (mounted) {
                          setState(() {
                            _isPosting = false;
                          });
                        }
                      }
                    }
                  : null,

              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xff1D9BF0),

                disabledBackgroundColor: const Color(
                  0xff1D9BF0,
                ).withOpacity(.35),

                minimumSize: const Size(74, 36),

                shape: const StadiumBorder(),
              ),

              child: _isPosting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      "Post",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xff1D9BF0),
                      child: Icon(Icons.person, color: Colors.white),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(280),
                            ],
                            controller: _controller,
                            focusNode: _focusNode,

                            keyboardType: TextInputType.multiline,

                            textCapitalization: TextCapitalization.sentences,

                            minLines: 8,
                            maxLines: null,

                            cursorColor: const Color(0xff1D9BF0),

                            style: const TextStyle(
                              fontSize: 22,
                              height: 1.35,
                              color: Colors.white,
                            ),

                            decoration: const InputDecoration(
                              border: InputBorder.none,

                              hintText: "What's happening?",

                              hintStyle: TextStyle(
                                color: Color(0xff71767B),
                                fontSize: 22,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              // Audience selector later
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xff2F3336),
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.public,
                                    color: Color(0xff1D9BF0),
                                    size: 16,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    "Everyone",
                                    style: TextStyle(
                                      color: Color(0xff1D9BF0),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Divider(height: 1, color: Color(0xff2F3336)),

            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    _ToolbarButton(
                      icon: Icons.image_outlined,
                      onTap: () {
                        // Image picker later
                      },
                    ),

                    _ToolbarButton(icon: Icons.gif_box_outlined, onTap: () {}),

                    _ToolbarButton(icon: Icons.poll_outlined, onTap: () {}),

                    _ToolbarButton(
                      icon: Icons.emoji_emotions_outlined,
                      onTap: () {},
                    ),

                    _ToolbarButton(
                      icon: Icons.location_on_outlined,
                      onTap: () {},
                    ),

                    const Spacer(),

                    Text(
                      "${_controller.text.length}/280",
                      style: TextStyle(
                        color: _controller.text.length >= 260
                            ? (_controller.text.length > 280
                                  ? Colors.red
                                  : Colors.orange)
                            : const Color(0xff71767B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ToolbarButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      splashRadius: 22,
      onPressed: onTap,
      icon: Icon(icon, color: const Color(0xff1D9BF0), size: 22),
    );
  }
}
