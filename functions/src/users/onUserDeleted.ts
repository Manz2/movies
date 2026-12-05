import { getDatabase } from "firebase-admin/database";
import { getFirestore } from "firebase-admin/firestore";
import { region } from "firebase-functions/v1";

// Firebase Auth lifecycle events are only available in 1st gen.
export const onUserDeleted = region("europe-west3")
  .runWith({ failurePolicy: true })
  .auth.user()
  .onDelete(async ({ uid }) => {
    const firestore = getFirestore();
    const results = await Promise.allSettled([
      firestore.recursiveDelete(firestore.collection("users").doc(uid)),
      getDatabase().ref("users").child(uid).remove(),
    ]);

    const failures = results.filter(result => result.status === "rejected");
    if (failures.length > 0) {
      throw new AggregateError(failures.map(({ reason }): unknown => reason), "User data deletion failed");
    }
  });
