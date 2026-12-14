import 'package:spotshare/core/error/failure.dart';

abstract final class CommentText {
  static const maxLength = 500;

  static ValidationFailure? validate(String value) {
    final length = value.trim().length;
    if (length == 0 || length > maxLength) {
      return const ValidationFailure('comment-length', field: 'text');
    }
    return null;
  }
}
