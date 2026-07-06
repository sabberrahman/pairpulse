const {onSchedule} = require("firebase-functions/v2/scheduler");
const {logger} = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

const db = admin.firestore();

exports.sendScheduledPrompts = onSchedule("every 5 minutes", async () => {
  const now = admin.firestore.Timestamp.now();

  const duePairsSnap = await db
    .collection("pairs")
    .where("nextPromptAt", "<=", now)
    .get();

  if (duePairsSnap.empty) {
    logger.info("No due prompts.");
    return;
  }

  for (const pairDoc of duePairsSnap.docs) {
    const pair = pairDoc.data();
    const pairId = pairDoc.id;
    const members = pair.members || [];
    const settings = pair.settings || {};

    const promptText = settings.promptText || "What are you doing right now?";
    const minutes = Math.max(15, Number(settings.promptMinutes || 60));

    // Store prompt in timeline once.
    await db.collection("pairs").doc(pairId).collection("activity").add({
      senderId: "system",
      senderName: "PairPulse",
      message: promptText,
      type: "prompt",
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Notify all members with pair id payload for quick reply actions.
    for (const uid of members) {
      const userSnap = await db.collection("users").doc(uid).get();
      const token = userSnap.data()?.fcmToken;
      if (!token) {
        continue;
      }

      await admin.messaging().send({
        token,
        notification: {
          title: "PairPulse Prompt",
          body: promptText,
        },
        data: {
          pairId,
          title: "PairPulse Prompt",
          body: promptText,
        },
      });
    }

    await db.collection("pairs").doc(pairId).set(
      {
        nextPromptAt: admin.firestore.Timestamp.fromDate(
          new Date(Date.now() + minutes * 60 * 1000),
        ),
      },
      {merge: true},
    );
  }
});
