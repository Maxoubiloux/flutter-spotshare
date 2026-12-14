import 'package:cloud_firestore/cloud_firestore.dart';

/// Shape of a `users/{uid}` document.
///
/// Every field read has a default: older documents, or documents created
/// before a field existed, still load.
class UserProfileDto {
  const UserProfileDto({
    required this.uid,
    required this.displayName,
    this.bio = '',
    this.avatarUrl,
    this.locale,
    this.themeMode = 'system',
    this.spotsCount = 0,
  });

  factory UserProfileDto.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};
    return UserProfileDto(
      uid: document.id,
      displayName: data['displayName'] as String? ?? '',
      bio: data['bio'] as String? ?? '',
      avatarUrl: data['avatarUrl'] as String?,
      locale: data['locale'] as String?,
      themeMode: data['themeMode'] as String? ?? 'system',
      spotsCount: (data['spotsCount'] as num?)?.toInt() ?? 0,
    );
  }

  final String uid;
  final String displayName;
  final String bio;
  final String? avatarUrl;
  final String? locale;
  final String themeMode;
  final int spotsCount;

  /// Fields written when the document is created.
  ///
  /// No `spotsCount`: the rules refuse it, only the Cloud Function writes
  /// it. `createdAt` is the server time, not the phone's clock.
  Map<String, dynamic> toCreateMap() {
    return {
      'displayName': displayName,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'locale': locale,
      'themeMode': themeMode,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
