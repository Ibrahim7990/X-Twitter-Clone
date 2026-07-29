import '../models/user_model.dart';

abstract class DiscoveryState {}

class DiscoveryInitial extends DiscoveryState {}

class DiscoveryLoading extends DiscoveryState {}

class DiscoveryLoaded extends DiscoveryState {
  final List<UserModel> users;

  DiscoveryLoaded(this.users);
}

class DiscoveryError extends DiscoveryState {
  final String message;

  DiscoveryError(this.message);
}
