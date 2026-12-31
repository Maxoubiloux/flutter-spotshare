import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_status.freezed.dart';

/// State of the synchronisation, shown by the banner.
@freezed
sealed class SyncStatus with _$SyncStatus {
  /// Everything is on the server.
  const factory SyncStatus.idle() = SyncIdle;
  const factory SyncStatus.syncing() = SyncRunning;
  const factory SyncStatus.pending(int count) = SyncPending;

  /// Actions refused by the server: the user must retry or discard them.
  const factory SyncStatus.failed(int count) = SyncFailed;
}
