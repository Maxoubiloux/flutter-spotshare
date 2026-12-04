// Shared test data (entities, Firestore JSON maps) used across tests.
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/spot/data/repositories/fake_spot_repository.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';

/// Fixed "now" so that dates in tests are deterministic.
final fixedNow = DateTime.utc(2026, 12, 1, 12);

/// The 12 demo spots of the fake repository, newest first.
final fakeSpots = buildDemoSpots(fixedNow);

/// A single complete spot.
final fakeSpot = fakeSpots.first;

/// A draft that passes `SpotRules.validateDraft`.
const validDraft = SpotDraft(
  title: 'Nouveau spot',
  description: 'Une description.',
  category: SpotCategory.cafe,
  tags: ['coffee'],
  address: '1 Rue de Rivoli, Paris',
  lat: 48.8566,
  lng: 2.3522,
  localPhotoPaths: ['/tmp/photo.jpg'],
);

/// A signed-in user.
const fakeUser = AppUser(
  uid: 'u1',
  email: 'alice@spotshare.app',
  displayName: 'Alice',
);
