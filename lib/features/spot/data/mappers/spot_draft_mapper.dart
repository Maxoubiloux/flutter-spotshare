import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';

// SpotDraft <-> JSON, to keep a creation or an edition in the outbox.

extension SpotDraftJson on SpotDraft {
  Map<String, Object?> toJson() => {
    'title': title,
    'description': description,
    'category': category.name,
    'tags': tags,
    'address': address,
    'lat': lat,
    'lng': lng,
    'localPhotoPaths': localPhotoPaths,
    'photoUrls': photoUrls,
  };
}

/// [id] is the spot id, stored in the pending operation itself.
SpotDraft spotDraftFromJson(String id, Map<String, Object?> json) {
  List<String> strings(String key) =>
      (json[key]! as List<Object?>).cast<String>();
  return SpotDraft(
    id: id,
    title: json['title']! as String,
    description: json['description']! as String,
    category: spotCategoryFromName(json['category']! as String),
    tags: strings('tags'),
    address: json['address']! as String,
    lat: (json['lat']! as num).toDouble(),
    lng: (json['lng']! as num).toDouble(),
    localPhotoPaths: strings('localPhotoPaths'),
    photoUrls: strings('photoUrls'),
  );
}

/// Firestore fields the author may write, on creation and on edition.
Map<String, Object?> spotFieldsFromDraft(
  SpotDraft draft, {
  required List<String> photoUrls,
  required String? thumbUrl,
}) => {
  'title': draft.title,
  'description': draft.description,
  'category': draft.category.name,
  'tags': draft.tags,
  'address': draft.address,
  'geo': GeoFirePoint(GeoPoint(draft.lat!, draft.lng!)).data,
  'photoUrls': photoUrls,
  'thumbUrl': thumbUrl,
  'updatedAt': FieldValue.serverTimestamp(),
};
