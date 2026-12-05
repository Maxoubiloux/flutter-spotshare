import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/data/datasources/geocoding_functions_data_source.dart';
import 'package:spotshare/features/location/data/datasources/geolocator_data_source.dart';
import 'package:spotshare/features/location/data/repositories/geocoding_repository_impl.dart';
import 'package:spotshare/features/location/data/repositories/location_repository_impl.dart';
import 'package:spotshare/features/location/domain/repositories/geocoding_repository.dart';
import 'package:spotshare/features/location/domain/repositories/location_repository.dart';
import 'package:spotshare/features/location/domain/usecases/get_current_position.dart';
import 'package:spotshare/features/location/domain/usecases/reverse_geocode.dart';
import 'package:spotshare/features/location/domain/usecases/search_address.dart';

// Dependency wiring of the location feature (GPS and geocoding). Used by
// the spot editor (F33) and the map (F22); tests override the repositories.

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => const LocationRepositoryImpl(GeolocatorDataSource()),
);

final geocodingRepositoryProvider = Provider<GeocodingRepository>(
  (ref) => GeocodingRepositoryImpl(
    GeocodingFunctionsDataSource(ref.watch(firebaseFunctionsProvider)),
  ),
);

final getCurrentPositionProvider = Provider<GetCurrentPosition>(
  (ref) => GetCurrentPosition(ref.watch(locationRepositoryProvider)),
);

final searchAddressProvider = Provider<SearchAddress>(
  (ref) => SearchAddress(ref.watch(geocodingRepositoryProvider)),
);

final reverseGeocodeProvider = Provider<ReverseGeocode>(
  (ref) => ReverseGeocode(ref.watch(geocodingRepositoryProvider)),
);

/// Current position, read once per screen (`autoDispose`). A failure
/// (permission refused, location off) becomes an `AsyncError` holding the
/// [Failure], displayed with `AppErrorView`.
final currentPositionProvider = FutureProvider.autoDispose<GeoPosition>(
  (ref) async => unwrap(await ref.watch(getCurrentPositionProvider)()),
);
