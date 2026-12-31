import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/presentation/media_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// The spot being edited, loaded once before the form is shown.
///
/// `null` when it does not exist. The cache may emit `null` before the server
/// answers, hence the wait for the first real value.
final spotToEditProvider = FutureProvider.autoDispose.family<Spot?, String>(
  (ref, id) => ref
      .watch(spotRepositoryProvider)
      .watchSpot(id)
      .firstWhere((spot) => spot != null)
      .timeout(const Duration(seconds: 8), onTimeout: () => null),
);

/// Content of the form. The argument is the spot id in edition, `null` in
/// creation.
class SpotEditorController extends Notifier<SpotDraft> {
  SpotEditorController(this.spotId);

  final String? spotId;

  late SpotDraft _initial;

  @override
  SpotDraft build() {
    final id = spotId;
    final spot = id == null ? null : ref.watch(spotToEditProvider(id)).value;
    return _initial = spot == null
        ? const SpotDraft()
        : SpotDraft(
            id: spot.id,
            title: spot.title,
            description: spot.description,
            category: spot.category,
            tags: spot.tags,
            address: spot.address,
            lat: spot.lat,
            lng: spot.lng,
            photoUrls: spot.photoUrls,
          );
  }

  /// Something would be lost by leaving the form.
  bool get isDirty => state != _initial;

  int get photoCount => state.photoUrls.length + state.localPhotoPaths.length;

  void setTitle(String value) => state = state.copyWith(title: value);

  void setDescription(String value) =>
      state = state.copyWith(description: value);

  void setCategory(SpotCategory value) =>
      state = state.copyWith(category: value);

  /// Ignores empty tags, duplicates and tags beyond the maximum.
  void addTag(String value) {
    final tag = value.trim().toLowerCase();
    if (tag.isEmpty ||
        state.tags.contains(tag) ||
        state.tags.length >= SpotRules.tagsMax) {
      return;
    }
    state = state.copyWith(tags: [...state.tags, tag]);
  }

  void removeTag(String tag) =>
      state = state.copyWith(tags: [...state.tags]..remove(tag));

  /// Takes or picks a photo. Returns the failure to show, if any.
  Future<Failure?> pickPhoto(PhotoSource source) async {
    final result = await ref.read(pickPhotoProvider)(source);
    if (!ref.mounted) return null;
    switch (result) {
      case Success(:final value):
        // `null`: the user cancelled.
        if (value != null) addPhoto(value.path);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  void addPhoto(String path) {
    if (photoCount >= SpotRules.photosMax) return;
    state = state.copyWith(localPhotoPaths: [...state.localPhotoPaths, path]);
  }

  /// After annotation: the drawn photo takes the place of the original.
  void replacePhoto(int index, String path) => state = state.copyWith(
    localPhotoPaths: [...state.localPhotoPaths]..[index] = path,
  );

  void removePhoto(int index) => state = state.copyWith(
    localPhotoPaths: [...state.localPhotoPaths]..removeAt(index),
  );

  /// Removes a photo already online (edition).
  void removeOnlinePhoto(String url) =>
      state = state.copyWith(photoUrls: [...state.photoUrls]..remove(url));

  void setLocation({
    required double lat,
    required double lng,
    required String address,
  }) => state = state.copyWith(lat: lat, lng: lng, address: address);
}

final spotEditorControllerProvider = NotifierProvider.autoDispose
    .family<SpotEditorController, SpotDraft, String?>(SpotEditorController.new);
