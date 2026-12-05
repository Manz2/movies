import { setGlobalOptions } from "firebase-functions/v2";

// Gleiche Region wie die Firestore-Datenbank.
setGlobalOptions({ region: "europe-west3" });
