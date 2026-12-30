import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { onDocumentWritten } from 'firebase-functions/v2/firestore';

/**
 * Keeps `users/{uid}.spotsCount` up to date, and removes the photos of a
 * deleted spot (the client cannot be trusted to do it).
 */
export const onSpotWritten = onDocumentWritten(
  { document: 'spots/{spotId}', retry: true },
  async (event) => {
    const before = event.data?.before;
    const after = event.data?.after;
    // An edition changes neither the count nor the folder.
    if (before?.exists && after?.exists) return;

    const authorId: unknown = (after?.data() ?? before?.data())?.authorId;
    if (typeof authorId !== 'string') return;

    if (!after?.exists) {
      await getStorage()
        .bucket()
        .deleteFiles({ prefix: `spots/${authorId}/${event.params.spotId}/` });
    }

    const db = getFirestore();
    const user = db.collection('users').doc(authorId);
    // Counted rather than incremented: a retried event stays correct.
    const count = await db.collection('spots').where('authorId', '==', authorId).count().get();
    if ((await user.get()).exists) {
      await user.update({ spotsCount: count.data().count });
    }
  },
);
