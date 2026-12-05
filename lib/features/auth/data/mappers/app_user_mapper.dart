import 'package:firebase_auth/firebase_auth.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';

/// Converts Firebase's [User] into the domain [AppUser], so that no
/// Firebase type leaves the data layer.
extension AppUserMapper on User {
  AppUser toAppUser() => AppUser(
    uid: uid,
    // Always set for email and Google accounts, the only ones we offer.
    email: email ?? '',
    displayName: displayName,
    photoUrl: photoURL,
  );
}
