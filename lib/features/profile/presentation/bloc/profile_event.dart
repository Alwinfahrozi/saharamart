// ================================
// lib/features/profile/presentation/bloc/profile_event.dart
// ================================

abstract class ProfileEvent {
  const ProfileEvent();
}

class ProfileInitializeRequested extends ProfileEvent {}

class ProfileRequested extends ProfileEvent {}

class ProfileUpdateRequested extends ProfileEvent {
  final Map<String, dynamic> profileData;

  const ProfileUpdateRequested({required this.profileData});
}

class ProfileAvatarUpdateRequested extends ProfileEvent {
  final String imagePath;

  const ProfileAvatarUpdateRequested({required this.imagePath});
}

class ProfilePasswordChangeRequested extends ProfileEvent {
  final String currentPassword;
  final String newPassword;

  const ProfilePasswordChangeRequested({
    required this.currentPassword,
    required this.newPassword,
  });
}