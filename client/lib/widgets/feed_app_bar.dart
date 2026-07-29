import 'package:flutter/material.dart';

class FeedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FeedAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.black.withOpacity(.95),

      centerTitle: true,

      title: Image.asset('assets/images/x_logo.jpg', height: 28),

      leadingWidth: 64,

      leading: Padding(
        padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
        child: GestureDetector(
          onTap: () {
            // Open profile drawer later
          },
          child: const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xff1D9BF0),
            child: Icon(Icons.person, color: Colors.white, size: 20),
          ),
        ),
      ),

      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: IconButton(
            splashRadius: 22,
            onPressed: () {
              // Search / Settings later
            },
            icon: const Icon(Icons.auto_awesome_outlined, color: Colors.white),
          ),
        ),
      ],

      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: const Color(0xff2F3336), height: .5),
      ),
    );
  }
}
