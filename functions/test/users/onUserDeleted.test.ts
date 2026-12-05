import functionsTest from "firebase-functions-test";
import { afterAll, beforeEach, describe, expect, it, vi } from "vitest";
import { onUserDeleted } from "../../src/users/onUserDeleted";

const { recursiveDelete, remove } = vi.hoisted(() => ({
  recursiveDelete: vi.fn<(path: string) => Promise<void>>(),
  remove: vi.fn<(path: string) => Promise<void>>(),
}));
vi.mock("firebase-admin/firestore", () => ({
  getFirestore: () => ({
    collection: (collection: string) => ({ doc: (uid: string) => `${collection}/${uid}` }),
    recursiveDelete,
  }),
}));
vi.mock("firebase-admin/database", () => ({
  getDatabase: () => ({
    ref: (collection: string) => ({ child: (uid: string) => ({ remove: () => remove(`${collection}/${uid}`) }) }),
  }),
}));

describe("onUserDeleted", () => {
  const testEnv = functionsTest();
  const user = testEnv.auth.makeUserRecord({ uid: "deleted-user" });
  afterAll(() => { testEnv.cleanup(); });
  beforeEach(() => {
    recursiveDelete.mockResolvedValue(undefined);
    remove.mockResolvedValue(undefined);
  });

  it("uses the European region and deletes only the deleted user's subtree in both stores", async () => {
    expect(onUserDeleted.__trigger.regions).toEqual(["europe-west3"]);
    await onUserDeleted.run(user, undefined);
    expect(recursiveDelete).toHaveBeenCalledExactlyOnceWith("users/deleted-user");
    expect(remove).toHaveBeenCalledExactlyOnceWith("users/deleted-user");
  });

  it.each([recursiveDelete, remove])("surfaces either failure for a retry and retries both deletions", async failingOperation => {
    failingOperation.mockRejectedValueOnce(new Error("Transient deletion failure"));
    await expect(onUserDeleted.run(user, undefined)).rejects.toThrow("User data deletion failed");
    await onUserDeleted.run(user, undefined);
    expect(recursiveDelete).toHaveBeenCalledTimes(2);
    expect(remove).toHaveBeenCalledTimes(2);
  });
});
