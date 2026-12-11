import 'package:freezed_annotation/freezed_annotation.dart';

part 'comment.freezed.dart';

@freezed
abstract class Comment with _$Comment {
  const factory Comment({
    required String id,
    required String spotId,
    required String authorId,
    required String authorName,
    String? authorAvatar,
    required String text,
    required DateTime createdAt,
    @Default(false) bool isPendingSync,
  }) = _Comment;
}
