import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/discovery_viewmodel.dart';
import '../core/discovery_state.dart';
import '../views/profile_screen.dart';

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(discoveryViewModelProvider.notifier).search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(discoveryViewModelProvider);

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,

        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () => Navigator.pop(context),
        ),

        titleSpacing: 0,

        title: TextField(
          controller: _searchController,

          onChanged: _onSearchChanged,

          cursorColor: const Color(0xff1D9BF0),

          style: const TextStyle(fontSize: 16),

          decoration: InputDecoration(
            hintText: "Search",

            hintStyle: const TextStyle(color: Color(0xff71767B)),

            prefixIcon: const Icon(
              CupertinoIcons.search,
              color: Color(0xff71767B),
            ),

            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(CupertinoIcons.clear_circled_solid),
                    onPressed: () {
                      _searchController.clear();

                      ref.read(discoveryViewModelProvider.notifier).search("");

                      setState(() {});
                    },
                  )
                : null,

            filled: true,

            fillColor: const Color(0xff202327),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Color(0xff1D9BF0), width: 2),
            ),
          ),
        ),
      ),

      body: Builder(
        builder: (_) {
          if (state is DiscoveryInitial) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.search,
                      size: 70,
                      color: Color(0xff71767B),
                    ),

                    SizedBox(height: 24),

                    Text(
                      "Search for people",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 12),

                    Text(
                      "Find people by their username and discover new accounts to follow.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xff71767B),
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is DiscoveryLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xff1D9BF0)),
            );
          }

          if (state is DiscoveryError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.grey,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
                    ),

                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed: () {
                        ref
                            .read(discoveryViewModelProvider.notifier)
                            .search(_searchController.text);
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is DiscoveryLoaded) {
            if (state.users.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.person_crop_circle_badge_xmark,
                        size: 70,
                        color: Color(0xff71767B),
                      ),

                      SizedBox(height: 24),

                      Text(
                        "No users found",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 10),

                      Text(
                        "Try searching with another username.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xff71767B),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),

              itemCount: state.users.length,

              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Color(0xff2F3336)),

              itemBuilder: (context, index) {
                final user = state.users[index];
                return ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(userId: user.id),
                      ),
                    );
                  },

                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),

                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor: const Color(0xff1D9BF0),
                    backgroundImage:
                        user.avatar != null && user.avatar!.isNotEmpty
                        ? NetworkImage(user.avatar!)
                        : null,
                    child: user.avatar == null || user.avatar!.isEmpty
                        ? Text(
                            user.username[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),

                  title: Text(
                    user.username,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "@${user.username.toLowerCase()}",
                        style: const TextStyle(
                          color: Color(0xff71767B),
                          fontSize: 14,
                        ),
                      ),

                      if (user.bio != null && user.bio!.isNotEmpty) ...[
                        const SizedBox(height: 4),

                        Text(
                          user.bio!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ],
                  ),

                  trailing: user.isFollowing
                      ? OutlinedButton(
                          onPressed: () async {
                            try {
                              await ref
                                  .read(discoveryViewModelProvider.notifier)
                                  .unfollowUser(user.id);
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
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xff536471)),
                            minimumSize: const Size(100, 36),
                          ),
                          child: const Text("Following"),
                        )
                      : FilledButton(
                          onPressed: () async {
                            try {
                              await ref
                                  .read(discoveryViewModelProvider.notifier)
                                  .followUser(user.id);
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
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            minimumSize: const Size(100, 36),
                          ),
                          child: const Text("Follow"),
                        ),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
