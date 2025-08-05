// ================================
// lib/features/profile/presentation/bloc/profile_state.dart
// ================================
import '../../domain/entities/profile.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final Profile profile;

  ProfileLoaded({required this.profile});
}

class ProfileError extends ProfileState {
  final String message;

  ProfileError({required this.message});
}

class ProfileUpdateSuccess extends ProfileState {
  final Profile profile;

  ProfileUpdateSuccess({required this.profile});
}

class ProfileAvatarUpdateSuccess extends ProfileState {
  final String avatarUrl;

  ProfileAvatarUpdateSuccess({required this.avatarUrl});
}

class ProfilePasswordChangeSuccess extends ProfileState {}
