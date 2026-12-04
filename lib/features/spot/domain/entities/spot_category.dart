/// Kind of place a spot describes.
///
/// The enum `name` is what gets stored (Firestore, Drift): never rename a
/// value without migrating the data.
enum SpotCategory { cafe, viewpoint, streetArt, restaurant, park, other }
