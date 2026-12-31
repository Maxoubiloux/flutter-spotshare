import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:spotshare/core/database/pending_op_type.dart';

export 'package:spotshare/core/database/pending_op_type.dart';

part 'pending_op.freezed.dart';

/// A user action saved on the device and waiting to be sent.
@freezed
abstract class PendingOp with _$PendingOp {
  const factory PendingOp({
    required String id,
    required PendingOpType type,

    /// Id of the spot concerned.
    required String entityId,

    /// Author of the action: it is only sent while this user is signed in.
    required String uid,

    /// Content of the action, JSON values only.
    required Map<String, Object?> payload,
    @Default(0) int attempts,
    String? lastError,
    required DateTime createdAt,
  }) = _PendingOp;

  const PendingOp._();

  /// Value of [attempts] for an action refused for good by the server.
  static const failedForGood = -1;

  bool get hasFailed => attempts == failedForGood;

  /// Wait before the next try: 2, 4, 8... seconds, at most 5 minutes.
  static Duration backoff(int attempts) =>
      // The exponent is capped too: 2^9 s is already above 5 minutes.
      Duration(seconds: min(1 << min(attempts, 9), 300));
}
