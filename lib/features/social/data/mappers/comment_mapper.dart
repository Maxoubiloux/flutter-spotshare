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
