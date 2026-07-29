import 'package:client/viewmodels/providers.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../core/discovery_state.dart';
import '../repositories/user_repository.dart';

final discoveryViewModelProvider =
    StateNotifierProvider.autoDispose<DiscoveryViewModel, DiscoveryState>((
      ref,
    ) {
      return DiscoveryViewModel(ref.read(userRepositoryProvider));
    });

class DiscoveryViewModel extends StateNotifier<DiscoveryState> {
  final UserRepository _repository;

  DiscoveryViewModel(this._repository) : super(DiscoveryInitial());
  // no auto-fetch in constructor — nothing to search yet

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = DiscoveryInitial(); // back to empty state, not an error
      return;
    }

    state = DiscoveryLoading();

    try {
      final users = await _repository.searchUsers(query);
      state = DiscoveryLoaded(users);
    } catch (e) {
      state = DiscoveryError(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  Future<void> followUser(int userId) async {
    if (state is! DiscoveryLoaded) return;

    final current = state as DiscoveryLoaded;

    final updated = current.users.map((user) {
      if (user.id != userId) return user;

      return user.copyWith(isFollowing: true);
    }).toList();

    state = DiscoveryLoaded(updated);

    try {
      await _repository.followUser(userId);
    } catch (e) {
      state = current;
      rethrow;
    }
  }

  Future<void> unfollowUser(int userId) async {
    if (state is! DiscoveryLoaded) return;

    final current = state as DiscoveryLoaded;

    final updated = current.users.map((user) {
      if (user.id != userId) return user;

      return user.copyWith(isFollowing: false);
    }).toList();

    state = DiscoveryLoaded(updated);

    try {
      await _repository.unfollowUser(userId);
    } catch (e) {
      state = current;
      rethrow;
    }
  }
}
