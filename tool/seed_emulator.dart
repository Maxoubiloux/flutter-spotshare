// Seeds the Firestore emulator with the 12 demo spots of FakeSpotRepository.
//
// Usage (emulators running):
//   dart run tool/seed_emulator.dart [host:port] [projectId]
// Defaults: localhost:8080 and the project of .firebaserc.
//
// Runs on the host machine with plain Dart: Flutter plugins such as
// cloud_firestore are not available here, so documents are written through
// the emulator REST API. The emulator only: never point it at production.
import 'dart:convert';
import 'dart:io';

import 'package:spotshare/features/spot/data/repositories/fake_spot_repository.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// Default project of `.firebaserc` (the emulator runs in single project
/// mode, so documents must be written under this id).
const _defaultProjectId = 'esgi-spotshare';

Future<void> main(List<String> args) async {
  final host = args.isEmpty ? 'localhost:8080' : args[0];
  final projectId = args.length > 1 ? args[1] : _defaultProjectId;
  final client = HttpClient();
  try {
    final spots = buildDemoSpots(DateTime.now().toUtc());
    for (final spot in spots) {
      final uri = Uri.parse(
        'http://$host/v1/projects/$projectId/databases/(default)'
        '/documents/spots/${spot.id}',
      );
      // PATCH creates or replaces: the script can be run several times.
      final request = await client.patchUrl(uri);
      // "owner" bypasses the security rules (emulator only).
      request.headers
        ..contentType = ContentType.json
        ..set(HttpHeaders.authorizationHeader, 'Bearer owner');
      request.write(jsonEncode({'fields': _fields(spot)}));
      final response = await request.close();
      await response.drain<void>();
      if (response.statusCode != HttpStatus.ok) {
        stderr.writeln('${spot.id}: HTTP ${response.statusCode}');
        exitCode = 1;
        return;
      }
    }
    stdout.writeln('${spots.length} spots written to $host');
  } on SocketException {
    stderr.writeln('Firestore emulator not reachable on $host.');
    exitCode = 1;
  } finally {
    client.close();
  }
}

/// A spot in the typed JSON format of the Firestore REST API.
Map<String, Object?> _fields(Spot spot) {
  Map<String, Object?> str(String v) => {'stringValue': v};
  Map<String, Object?> date(DateTime v) => {
    'timestampValue': v.toUtc().toIso8601String(),
  };
  Map<String, Object?> strings(List<String> v) => {
    'arrayValue': {
      'values': [for (final s in v) str(s)],
    },
  };
  return {
    'authorId': str(spot.authorId),
    'authorName': str(spot.authorName),
    'title': str(spot.title),
    'description': str(spot.description),
    'category': str(spot.category.name),
    'address': str(spot.address),
    'tags': strings(spot.tags),
    'photoUrls': strings(spot.photoUrls),
    if (spot.thumbUrl case final thumb?) 'thumbUrl': str(thumb),
    'geo': {
      'mapValue': {
        'fields': {
          'geohash': str(geohash(spot.lat, spot.lng)),
          'geopoint': {
            'geoPointValue': {'latitude': spot.lat, 'longitude': spot.lng},
          },
        },
      },
    },
    'ratingAvg': {'doubleValue': spot.ratingAvg},
    'ratingCount': {'integerValue': '${spot.ratingCount}'},
    'likesCount': {'integerValue': '${spot.likesCount}'},
    'commentsCount': {'integerValue': '${spot.commentsCount}'},
    'createdAt': date(spot.createdAt),
    'updatedAt': date(spot.updatedAt ?? spot.createdAt),
  };
}

/// Standard geohash encoding, same precision (9) as geoflutterfire_plus.
///
/// Repeatedly halves the longitude then latitude intervals; each choice is
/// one bit, and every 5 bits give one base-32 character.
String geohash(double lat, double lng, {int precision = 9}) {
  const base32 = '0123456789bcdefghjkmnpqrstuvwxyz';
  var latRange = [-90.0, 90.0];
  var lngRange = [-180.0, 180.0];
  final hash = StringBuffer();
  var bits = 0;
  var bitCount = 0;
  var evenBit = true; // even bits encode the longitude
  while (hash.length < precision) {
    final range = evenBit ? lngRange : latRange;
    final value = evenBit ? lng : lat;
    final mid = (range[0] + range[1]) / 2;
    bits <<= 1;
    if (value >= mid) {
      bits |= 1;
      range[0] = mid;
    } else {
      range[1] = mid;
    }
    if (evenBit) {
      lngRange = range;
    } else {
      latRange = range;
    }
    evenBit = !evenBit;
    if (++bitCount == 5) {
      hash.write(base32[bits]);
      bits = 0;
      bitCount = 0;
    }
  }
  return hash.toString();
}
