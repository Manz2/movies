// Muss als Erstes importiert werden: setzt die globalen Optionen, bevor
// Functions definiert werden.
import "./lib/options";

import { initializeApp } from "firebase-admin/app";

initializeApp();

export * from "./ai";
export * from "./alerts";
export * from "./users";
