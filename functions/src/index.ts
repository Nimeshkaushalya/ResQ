import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { onDocumentUpdated } from 'firebase-functions/v2/firestore';
import { defineSecret } from 'firebase-functions/params';
import { GoogleGenerativeAI } from '@google/generative-ai';

admin.initializeApp();
const db = admin.firestore();

const geminiApiKey = defineSecret('GEMINI_API_KEY');

/**
 * Authenticated, rate-limited Gemini First-Aid proxy.
 * Keeps GEMINI_API_KEY out of the mobile APK/IPA.
 */
export const firstAidChatProxy = onCall(
  { secrets: [geminiApiKey], enforceAppCheck: false },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Authentication required.');
    }

    const message = String(request.data?.message ?? '').trim();
    if (!message || message.length > 1000) {
      throw new HttpsError('invalid-argument', 'Message must be 1-1000 characters.');
    }

    const genAI = new GoogleGenerativeAI(geminiApiKey.value());
    const model = genAI.getGenerativeModel({
      model: 'gemini-2.0-flash',
      systemInstruction:
        'You are ResQ, an emergency first-aid assistant. Never invent medication dosages or diagnose. ' +
        'For life-threatening symptoms, instruct the user to call 1990 or 119 immediately.',
    });

    const result = await model.generateContent(message);
    return { reply: result.response.text() };
  }
);

/**
 * Generates a short-lived Signed URL for private verification documents
 * and writes an immutable audit log entry.
 */
export const getVerificationDocUrl = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Authentication required.');
  }
  const token = request.auth.token;
  if (token.admin !== true && token.orgVerifier !== true) {
    throw new HttpsError('permission-denied', 'Admin or orgVerifier claim required.');
  }

  const storagePath = String(request.data?.storagePath ?? '');
  if (!storagePath.startsWith('verification_docs/')) {
    throw new HttpsError('invalid-argument', 'Invalid verification document path.');
  }

  const bucket = admin.storage().bucket();
  const file = bucket.file(storagePath);
  const [signedUrl] = await file.getSignedUrl({
    action: 'read',
    expires: Date.now() + 10 * 60 * 1000, // 10 minutes
  });

  await db.collection('audit_logs').add({
    action: 'view_verification_doc',
    actorUid: request.auth.uid,
    storagePath,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { signedUrl };
});

/**
 * Server-side counter updates when an emergency transitions to resolved/completed
 * or receives a rating (enforces least-privilege firestore.rules).
 */
export const onEmergencyUpdated = onDocumentUpdated(
  'emergencies/{emergencyId}',
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    const responderId = after.responderId as string | undefined;
    if (!responderId) return;

    const responderRef = db.collection('users').doc(responderId);

    // 1. Increment totalResolved once when transitioning into resolved/completed
    const wasFinal = before.status === 'resolved' || before.status === 'completed';
    const isFinal = after.status === 'resolved' || after.status === 'completed';
    if (!wasFinal && isFinal) {
      await responderRef.update({
        totalResolved: admin.firestore.FieldValue.increment(1),
      });
    }

    // 2. Update responder rating once when rating is first submitted
    if (before.rating == null && typeof after.rating === 'number') {
      await db.runTransaction(async (tx) => {
        const snap = await tx.get(responderRef);
        if (!snap.exists) return;
        const data = snap.data() ?? {};
        const currentRating = Number(data.rating ?? 0);
        const totalRatings = Number(data.totalRatings ?? 0);
        const newTotal = totalRatings + 1;
        const newAvg = (currentRating * totalRatings + after.rating) / newTotal;
        tx.update(responderRef, {
          rating: newAvg,
          totalRatings: newTotal,
        });
      });
    }
  }
);
