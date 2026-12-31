import 'package:spotshare/features/social/data/dtos/comment_dto.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';

Comment commentFromDto(CommentDto dto, String spotId) {
  return Comment(
    id: dto.id,
    spotId: spotId,
    authorId: dto.authorId,
    authorName: dto.authorName,
    authorAvatar: dto.authorAvatar,
    text: dto.text,
    createdAt: dto.createdAt,
  );
}

CommentDto commentToDto(Comment comment) {
  return CommentDto(
    id: comment.id,
    authorId: comment.authorId,
    authorName: comment.authorName,
    authorAvatar: comment.authorAvatar,
    text: comment.text,
    createdAt: comment.createdAt,
  );
}

// Comment <-> JSON, to keep a comment in the outbox.

Map<String, Object?> commentToJson(Comment comment) => {
  'id': comment.id,
  'authorId': comment.authorId,
  'authorName': comment.authorName,
  'authorAvatar': comment.authorAvatar,
  'text': comment.text,
  'createdAt': comment.createdAt.millisecondsSinceEpoch,
};

Comment commentFromJson(String spotId, Map<String, Object?> json) => Comment(
  id: json['id']! as String,
  spotId: spotId,
  authorId: json['authorId']! as String,
  authorName: json['authorName']! as String,
  authorAvatar: json['authorAvatar'] as String?,
  text: json['text']! as String,
  createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']! as int),
  isPendingSync: true,
);
