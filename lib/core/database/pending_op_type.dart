/// Kinds of writes that can be deferred until the network is back.
/// Stored by name (`textEnum`), so new values must be appended, never renamed.
///
/// Pure Dart, in its own file: the domain layer uses it without Drift.
enum PendingOpType { createSpot, updateSpot, toggleLike, addComment, rateSpot }
