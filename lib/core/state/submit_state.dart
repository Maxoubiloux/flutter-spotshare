// Pure Dart: shared by every form controller (auth, profile, comments,
// ratings, spot editor).
import 'package:spotshare/core/error/failure.dart';

/// State of a form submission: the four explicit cases required by the
/// subject (initial / loading / success / error).
///
/// We use this sealed class rather than `AsyncValue` because a form has a
/// real "nothing submitted yet" state, and because success is a one-shot
/// event (navigate, show a snackbar) rather than data to display.
/// Consume it with an exhaustive `switch`.
sealed class SubmitState {
  const SubmitState();
}

/// Nothing submitted yet (or the form was reset).
final class SubmitInitial extends SubmitState {
  const SubmitInitial();
}

/// A submission is in progress: the submit button is disabled.
final class SubmitLoading extends SubmitState {
  const SubmitLoading();
}

/// The submission succeeded.
final class SubmitSuccess extends SubmitState {
  const SubmitSuccess([this.id]);

  /// Id of the created resource, when there is one (e.g. the new spot id,
  /// used to navigate to it). `null` for actions such as signing in.
  final String? id;
}

/// The submission failed with a domain [failure], translated by the UI.
final class SubmitFailure extends SubmitState {
  const SubmitFailure(this.failure);
  final Failure failure;
}
