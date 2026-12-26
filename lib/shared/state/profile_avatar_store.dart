import 'package:flutter/foundation.dart';

/// Holds the profile picture the user picks from the gallery so the very same
/// image can be shown on both the profile page and the dashboard.
///
/// A single in-memory instance is shared across the app (no backend), the same
/// way [LogisticsSession] keeps the signed-up user's details.
class ProfileAvatarStore extends ChangeNotifier {
  ProfileAvatarStore._();

  static final ProfileAvatarStore instance = ProfileAvatarStore._();

  String? _avatarPath;
  String? get avatarPath => _avatarPath;

  /// Save the freshly picked image path and notify every listener (profile +
  /// dashboard) so they all rebuild with the new picture.
  void setAvatar(String? path) {
    _avatarPath = path;
    notifyListeners();
  }
}
