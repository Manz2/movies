import { getDatabase } from "firebase-admin/database";
import { getMessaging } from "firebase-admin/messaging";
import * as logger from "firebase-functions/logger";
import { onSchedule } from "firebase-functions/v2/scheduler";

import { fetchFlatrateAvailability } from "../lib/tmdb";

/**
 * RTDB-Knoten `users/{uid}`, soweit hier benötigt:
 * `notifications/{fcmToken}/{id}_{mediaType}`.
 */
type Users = Record<
  string,
  { notifications?: Record<string, Record<string, { title?: string }>> }
>;

export const checkAvailability = onSchedule(
  {
    schedule: "0 9 * * *",
    timeZone: "Europe/Berlin",
  },
  async () => {
    const apiKey = process.env.TMDB_API_KEY;
    if (!apiKey) {
      // Ohne Key würde jeder Titel einzeln mit HTTP 401 scheitern.
      logger.error("TMDB_API_KEY fehlt (functions/.env) – Lauf abgebrochen");
      return;
    }

    const snapshot = await getDatabase().ref("users").once("value");
    const users = snapshot.val() as Users | null;

    if (!users) {
      logger.info("Keine Nutzer gefunden");
      return;
    }

    for (const [uid, user] of Object.entries(users)) {
      for (const [token, titles] of Object.entries(user.notifications ?? {})) {
        for (const [key, entry] of Object.entries(titles)) {
          const [id = "", mediaType = ""] = key.split("_");

          try {
            const { available, providerNames } = await fetchFlatrateAvailability(
              mediaType,
              id,
              apiKey,
            );
            if (!available) continue;

            logger.info("Sende Benachrichtigung", {
              uid,
              token: `${token.slice(0, 8)}…`,
              id,
              mediaType,
            });

            await getMessaging().send({
              token,
              data: {
                id,
                mediaType,
                click_action: "FLUTTER_NOTIFICATION_CLICK",
              },
              notification: {
                title: `${String(entry.title)} jetzt verfügbar!`,
                body:
                  providerNames.length > 0
                    ? `Ab sofort zum Streamen bei ${providerNames.join(", ")} verfügbar! 🎉`
                    : "Ab sofort zum Streamen verfügbar! 🎉",
              },
            });
          } catch (error) {
            // Ein Fehler bei einem Titel bricht den Lauf nicht ab.
            logger.error(`Fehler bei Titel ${id} (${mediaType})`, error);
          }
        }
      }
    }
  },
);
