import { getFirestore } from 'firebase-admin/firestore';
import {
  onDocumentCreated,
  onDocumentDeleted,
  onDocumentWritten,
} from 'firebase-functions/v2/firestore';

const commentPath = 'spots/{spotId}/comments/{commentId}';
const blockedWords = /(?:^|[^\p{L}\p{N}])(?:connard|connasse|fuck|shit)(?=$|[^\p{L}\p{N}])/iu;

async function updateCommentCount(spotId: string, createdCommentId?: string): Promise<void> {
  const db = getFirestore();
  const spot = db.collection('spots').doc(spotId);
  const comments = spot.collection('comments');

  await db.runTransaction(async (transaction) => {
    const parent = await transaction.get(spot);
    if (!parent.exists) return;

    const createdComment = createdCommentId
      ? await transaction.get(comments.doc(createdCommentId))
      : undefined;
    const text: unknown = createdComment?.data()?.text;
    const count = await transaction.get(comments.count());
    let total = count.data().count;
    if (createdComment?.exists && typeof text === 'string' && blockedWords.test(text)) {
      transaction.delete(createdComment.ref);
      total--;
    }
    // Count the current documents so repeated or out-of-order events are safe.
    if (parent.get('commentsCount') !== total) {
      transaction.update(spot, { commentsCount: total });
    }
  });
}

export const onCommentCreated = onDocumentCreated(
  { document: commentPath, retry: true },
  async (event) => updateCommentCount(event.params.spotId, event.params.commentId),
);

export const onCommentDeleted = onDocumentDeleted(
  { document: commentPath, retry: true },
  async (event) => updateCommentCount(event.params.spotId),
);

const likePath = 'spots/{spotId}/likes/{uid}';

async function updateLikeCount(spotId: string): Promise<void> {
  const db = getFirestore();
  const spot = db.collection('spots').doc(spotId);

  await db.runTransaction(async (transaction) => {
    const parent = await transaction.get(spot);
    if (!parent.exists) return;

    // Count the current likes instead of adding +1 / -1, so that a retried
    // or out-of-order event can never shift the counter.
    const count = await transaction.get(spot.collection('likes').count());
    const total = count.data().count;
    if (parent.get('likesCount') !== total) {
      transaction.update(spot, { likesCount: total });
    }
  });
}

// One like document per user (`likes/{uid}`): created on like, deleted on
// unlike. The client never writes `likesCount` (refused by the rules).
export const onLikeWritten = onDocumentWritten(
  { document: likePath, retry: true },
  async (event) => {
    const before = event.data?.before.exists ?? false;
    const after = event.data?.after.exists ?? false;
    // An update (forbidden by the rules) does not change the count.
    if (before === after) return;
    await updateLikeCount(event.params.spotId);
  },
);
